/* The observed state types and helpers come from the actual emitted C. */
#define main fixture_main
#include REPLAY_C
#undef main

#include <float.h>
#include <inttypes.h>
#include <limits.h>
#include <stdio.h>

_Static_assert(FLT_RADIX == 2 && DBL_MANT_DIG == 53 && DBL_MAX_EXP == 1024,
               "periodic replay requires binary64 double");

static int sequence_count, step_calls, state_rows;
static const int units[] = {1, 2, 4, 8, 32, 240};

/* The corpus has exact dyadic public state. Reject nonintegral encodings. */
static int exact_int(double x) {
    if (!isfinite(x) || x < INT_MIN || x > INT_MAX || (double)(int)x != x) {
        fputs("state has no exact integer encoding\n", stderr);
        exit(1);
    }
    return (int)x;
}

static void observe(FILE *trace, int length, const int *word) {
    Counter counter = Counter_new();
    Swap swap = Swap_new();
    for (int step = 0; step <= length; ++step) {
        int input = 0;
        if (step > 0) {
            input = word[step - 1];
            Counter_step(&counter, (double)input / 256.0);
            Swap_step(&swap, (double)input / 256.0);
            step_calls += 2;
        }
        fprintf(trace, "state|%d|%d|%d|%d|Counter|%d|%d|%" PRId64 "\n",
                sequence_count, length, step, input, exact_int(counter.ticks),
                exact_int(counter.t * 256.0), counter.__every_0_acc);
        fprintf(trace, "state|%d|%d|%d|%d|Swap|%d|%d|%" PRId64 "\n",
                sequence_count, length, step, input, exact_int(swap.a),
                exact_int(swap.b), swap.__every_0_acc);
        state_rows += 2;
    }
    ++sequence_count;
}

static void enumerate(FILE *trace, int length, int offset, int *word) {
    if (offset == length) {
        observe(trace, length, word);
        return;
    }
    for (size_t i = 0; i < sizeof units / sizeof units[0]; ++i) {
        word[offset] = units[i];
        enumerate(trace, length, offset + 1, word);
    }
}

int main(int argc, char **argv) {
    if (argc != 2) return 1;
    FILE *trace = fopen(argv[1], "wb");
    if (trace == NULL) return 1;

    int word[3] = {0};
    fputs("periodic-flow-v1\n", trace);
    for (int length = 0; length <= 3; ++length) {
        enumerate(trace, length, 0, word);
    }
    fprintf(trace, "end|%d|%d|%d\n", sequence_count, step_calls, state_rows);
    int error = ferror(trace);
    return fclose(trace) == EOF || error;
}
