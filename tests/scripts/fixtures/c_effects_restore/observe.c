#include <stdio.h>

#define main effects_fixture_main
#include REPLAY_C
#undef main

/* Compare slot values to valid identities without dereferencing them. */
static const char *log_id(void)
{
    if (_current_Log_handler == NULL) return "NULL";
    if (_current_Log_handler == &_Console_Log_vtable) return "Console";
    if (_current_Log_handler == &_Both_Log_vtable) return "Both";
    return "unknown";
}

static const char *audit_id(void)
{
    if (_current_Audit_handler == NULL) return "NULL";
    if (_current_Audit_handler == &_Ledger_Audit_vtable) return "Ledger";
    if (_current_Audit_handler == &_Both_Audit_vtable) return "Both";
    return "unknown";
}

int main(void)
{
    Log_Handler *const log_seeds[] = {NULL, &_Console_Log_vtable, &_Both_Log_vtable};
    Audit_Handler *const audit_seeds[] = {NULL, &_Ledger_Audit_vtable, &_Both_Audit_vtable};
    int calls = 0;
    puts("flow-c-effects-restore|1");
    for (int log = 0; log < 3; ++log) {
        for (int audit = 0; audit < 3; ++audit) {
            _current_Log_handler = log_seeds[log];
            _current_Audit_handler = audit_seeds[audit];
            /* Both calls share the same slots. Effect output uses this stream. */
            for (int rep = 0; rep < 2; ++rep) {
                printf("before|%d|%d|%d|%s|%s\n", log, audit, rep, log_id(), audit_id());
                int result = effects_fixture_main();
                ++calls;
                printf("after|%d|%d|%d|%s|%s|%d\n", log, audit, rep, log_id(), audit_id(), result);
            }
        }
    }
    printf("end|%d\n", calls);
    return ferror(stdout) || fflush(stdout) == EOF;
}
