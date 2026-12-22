/* Same translation unit as deep and the compiler's private aggregate types. */
#define main legacy_main
#include REPLAY_C
#undef main

#include <inttypes.h>
#include <stdio.h>

static void observe(FILE *trace, int32_t v, int32_t m, int32_t t) {
    Top x = { .mid = { .leaf = { .v = v }, .m = m }, .t = t };
    fprintf(trace, "case|%" PRId32 "|%" PRId32 "|%" PRId32 "|%" PRId32 "\n",
            v, m, t, deep(x));
}

int main(int argc, char **argv) {
    if (argc != 2) return 1;
    FILE *trace = fopen(argv[1], "wb");
    if (trace == NULL) return 1;
    fputs("flow-ordered-match|1\n", trace);
    observe(trace, -1, 1, -1);
    for (int32_t v = -2; v <= 1; ++v) {
        for (int32_t m = -2; m <= 1; ++m) {
            for (int32_t t = -2; t <= 1; ++t) {
                if (v != -1 || m != 1 || t != -1) {
                    observe(trace, v, m, t);
                }
            }
        }
    }
    fputs("end|64\n", trace);
    int error = ferror(trace);
    return fclose(trace) == EOF || error;
}
