/* The only instrumentation sites surround the original fixture's finite call. */
#define main gramian_fixture_main
#include REPLAY_C
#undef main

#include <float.h>
#include <stdio.h>
#include <string.h>

_Static_assert(FLT_RADIX == 2 && DBL_MANT_DIG == 53 && DBL_MAX_EXP == 1024 &&
               sizeof(double) == 8 && sizeof(int32_t) == 4, "native binary64 replay frame");

static FILE *trace;
static double original[8];
static int calls;
static int observed;

static int system_shape(DynamicalSystem sys) {
    return sys.n == 2 && sys.m == 1 && sys.p == 1 &&
           sys.A.rows == 2 && sys.A.cols == 2 &&
           sys.B.rows == 2 && sys.B.cols == 1 &&
           sys.C.rows == 1 && sys.C.cols == 2;
}

static void gramian_before(DynamicalSystem sys) {
    if (++calls != 1 || !system_shape(sys))
        return;
    memcpy(original, sys.A.data, 4 * sizeof(double));
    memcpy(original + 4, sys.B.data, 2 * sizeof(double));
    memcpy(original + 6, sys.C.data, 2 * sizeof(double));
}

static int input_matches(DynamicalSystem sys) {
    return system_shape(sys) &&
           memcmp(original, sys.A.data, 4 * sizeof(double)) == 0 &&
           memcmp(original + 4, sys.B.data, 2 * sizeof(double)) == 0 &&
           memcmp(original + 6, sys.C.data, 2 * sizeof(double)) == 0;
}

static int frame(int32_t kind, int32_t steps, Matrix W, double sum) {
    const int32_t header[2] = {kind, steps};
    return W.rows == 2 && W.cols == 2 &&
           fwrite(header, sizeof(header[0]), 2, trace) == 2 &&
           fwrite(W.data, sizeof(double), 4, trace) == 4 &&
           fwrite(&sum, sizeof(sum), 1, trace) == 1;
}

static int ladder(DynamicalSystem sys) {
    for (int32_t steps = 0; steps <= 50; ++steps) {
        double work[4][6] = {
            {81, 71, 71, 71, 71, 82}, {81, 71, 71, 71, 71, 82},
            {81, 71, 71, 71, 71, 82}, {81, 71, 71, 71, 71, 82}
        };
        Matrix W = gramian_finite_horizon(sys, horizon_finite(steps),
            work[0] + 1, work[1] + 1, work[2] + 1, work[3] + 1);
        for (int i = 0; i < 4; ++i)
            if (work[i][0] != 81 || work[i][5] != 82)
                return 0;
        if (work[2][3] != 71 || work[2][4] != 71 || W.data != work[0] + 1 ||
            !input_matches(sys) || !frame(0, steps, W, matrix_trace(W)))
            return 0;
    }
    return 1;
}

static void gramian_after(DynamicalSystem sys, int32_t steps, Matrix W, double sum) {
    const double expected[8] = {1.0, 0.1, 0.0, 1.0, 0.0, 0.1, 1.0, 0.0};
    if (calls == 1 && steps == 50 && memcmp(original, expected, sizeof(original)) == 0 &&
        input_matches(sys) && ladder(sys) && frame(1, steps, W, sum))
        observed = 1;
}

int main(int argc, char **argv) {
    if (argc != 2 && (argc != 3 || strcmp(argv[2], "--nul-suffix") != 0))
        return 1;
    trace = fopen(argv[1], "wbx");
    if (trace == NULL)
        return 1;
    int ok = gramian_fixture_main() == 0 && observed && calls == 1;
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
