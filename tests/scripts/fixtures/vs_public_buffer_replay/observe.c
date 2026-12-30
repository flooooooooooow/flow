#include "subject.h"
#include <inttypes.h>
#include <stdio.h>

static void snapshot(FILE *trace, const int32_t words[6]) {
    for (size_t cell = 0; cell < 6; ++cell) {
        fprintf(trace, "|%" PRId32, words[cell]);
    }
}

int main(int argc, char **argv) {
    if (argc != 2) {
        return 1;
    }
    FILE *trace = fopen(argv[1], "wb");
    if (trace == NULL) {
        return 1;
    }
    fputs("public-buffer-v1\n", trace);
    for (int32_t public_input = 0; public_input < 16; ++public_input) {
        for (int32_t secret = 0; secret < 256; ++secret) {
            int32_t words[6] = {101, -29, -1001, 1002, -203, 307};
            flowc_span_int32_t span = {words + 2, 2};
            fprintf(trace, "case|%" PRId32 "|%" PRId32, public_input, secret);
            snapshot(trace, words);
            int32_t result = flow_export_public_buffer(span, public_input, secret);
            snapshot(trace, words);
            fprintf(trace, "|%" PRId32 "\n", result);
        }
    }
    fputs("end\n", trace);
    int failed = ferror(trace);
    return fclose(trace) != 0 || failed;
}
