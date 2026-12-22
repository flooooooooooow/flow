/* Keep the emitted loops and observe the live local arrays in their own TU. */
#define main simd_fixture_main
#include REPLAY_C
#undef main

#include <float.h>
#include <stdio.h>
#include <string.h>

_Static_assert(FLT_RADIX == 2 && FLT_MANT_DIG == 24 && FLT_MAX_EXP == 128 &&
               sizeof(float) == 4 && sizeof(int32_t) == 4, "binary32 frame layout");
#if REPLAY_ROUTE != 1
_Static_assert(FLOWC_HAS_V128 == 1, "the vector lanes must run");
#endif

static FILE *trace;
static int next_phase;
static int write_ok = 1;

static void simd_observe(int phase, const float *a, const float *b, const float *c) {
    const int32_t header[2] = {REPLAY_ROUTE, phase};
    if (!write_ok || phase != next_phase++) {
        write_ok = 0;
        return;
    }
    write_ok = fwrite(header, sizeof(header[0]), 2, trace) == 2 &&
               fwrite(a, sizeof(*a), 8, trace) == 8 &&
               fwrite(b, sizeof(*b), 8, trace) == 8 &&
               fwrite(c, sizeof(*c), 8, trace) == 8;
}

int main(int argc, char **argv) {
    if (argc != 2 && (argc != 3 || strcmp(argv[2], "--nul-suffix") != 0))
        return 1;
    trace = fopen(argv[1], "wbx");
    if (trace == NULL)
        return 1;
    int ok = simd_fixture_main() == 0 && write_ok && next_phase == 3;
    if (ok && argc == 3) {
        static const char suffix[] = "\0suffix";
        ok = fwrite(suffix, 1, sizeof suffix - 1, trace) == sizeof suffix - 1;
    }
    if (fflush(trace) == EOF)
        ok = 0;
    if (fclose(trace) == EOF)
        ok = 0;
    return !ok;
}
