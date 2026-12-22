/* The emitted header supplies the ABI declaration under test. */
#include "pick.h"
#include <inttypes.h>
#include <stdio.h>

typedef int32_t (*Callback)(int32_t);

static const char *phase;
static const char *entry_phase;
static unsigned picks, entries;
static char tag;
static int32_t arg, result;

static int32_t entered(char callback_tag, int32_t value) {
    ++entries;
    tag = callback_tag;
    arg = value;
    entry_phase = phase;
    result = 42;
    return result;
}

static int32_t callback_a(int32_t value) { return entered('A', value); }
static int32_t callback_b(int32_t value) { return entered('B', value); }

static void snapshot(char name, const char *when, void *input, void *output,
                     char has_output, int32_t caller_result) {
    printf("snap|%c|%s|%" PRIxPTR "|%c|%" PRIxPTR "|%u|%u|%c|%" PRId32 "|%s|%" PRId32 "|%" PRId32 "\n",
           name, when, (uintptr_t)input, has_output, (uintptr_t)output, picks,
           entries, tag, arg, entry_phase, result, caller_result);
}

static void trace(char name, Callback callback) {
    void *input = (void *)callback;
    phase = entry_phase = "-";
    picks = entries = 0;
    tag = '-';
    arg = result = 0;
    snapshot(name, "pre", input, NULL, 'n', 0);

    phase = "pick";
    ++picks;
    void *output = flow_export_pick(callback);
    snapshot(name, "post-pick", input, output, 'y', 0);

    phase = "caller";
    int32_t caller_result = 0;
    /* Convert and invoke only after matching the nonnull live input callback. */
    if (input != NULL && output == input)
        caller_result = ((Callback)output)(21);
    snapshot(name, "post-call", input, output, 'y', caller_result);
}

int main(void) {
    printf("lane|c|%" PRIxPTR "|%" PRIxPTR "\n",
           (uintptr_t)(void *)callback_a, (uintptr_t)(void *)callback_b);
    trace('A', callback_a);
    trace('B', callback_b);
    trace('N', NULL);
    puts("end|c");
    return 0;
}
