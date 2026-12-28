/* Include the exact emitted translation unit to reach its private wrappers. */
#define main field_fixture_main
#include REPLAY_C
#undef main

#include <float.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

_Static_assert(FLT_RADIX == 2 && DBL_MANT_DIG == 53 && DBL_MAX_EXP == 1024,
               "field stencil replay requires binary64");

static int report(FILE *trace, const double *values) {
    for (int i = 0; i < 10; ++i) {
        double scaled = values[i] * 64.0;
        if (!isfinite(scaled) || scaled < -65536.0 || scaled > 65536.0 ||
            scaled != (int)scaled || (scaled == 0.0 && signbit(scaled)) ||
            fprintf(trace, " %d", (int)scaled) < 0)
            return 0;
    }
    return 1;
}

static int observe(FILE *trace) {
    const int numerators[] = {0, 1, 2, 4};
    for (int field = 0; field < 2; ++field) {
        for (int sample = 0; sample < 17; ++sample) {
            for (int rate = 0; rate < 4; ++rate) {
                double input[10] = {71, 0, 0, 0, 0, 0, 0, 0, 0, 72};
                if (sample != 0)
                    input[1 + (sample - 1) / 2] = sample % 2 ? 1.0 : -1.0;
                for (int step = 1; step <= 2; ++step) {
                    double output[10] = {81, 7, 7, 7, 7, 7, 7, 7, 7, 82};
                    double r = numerators[rate] / 8.0;
                    if (field == 0)
                        A_field_step(input + 1, output + 1, r);
                    else
                        B_field_step(input + 1, output + 1, r);
                    if (fprintf(trace, "%d %d %d %d", field, sample, rate, step) < 0 ||
                        !report(trace, input) || !report(trace, output) || fputc('\n', trace) == EOF)
                        return 0;
                    for (int i = 1; i <= 8; ++i)
                        input[i] = output[i];
                }
            }
        }
    }
    return 1;
}

int main(int argc, char **argv) {
    if (argc != 2 && (argc != 3 || strcmp(argv[2], "--nul-suffix") != 0))
        return 1;
    FILE *trace = fopen(argv[1], "wbx");
    if (trace == NULL)
        return 1;
    int ok = observe(trace);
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
