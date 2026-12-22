#include "span.h"
#include <assert.h>
#include <inttypes.h>
#include <stdio.h>

static void snapshot(const char *phase, int32_t value, const int32_t words[8]) {
    printf("%s|%" PRId32, phase, value);
    for (size_t cell = 0; cell < 8; ++cell)
        printf("|%" PRId32, words[cell]);
    putchar('\n');
}

static void observe(int32_t offset, int32_t len, int32_t fill) {
    int32_t words[8] = {101, -9, 2, 17, -6, 5, -203, 307};
    assert(offset >= 0 && offset < 8 && len >= 0 && len < 8 - offset);
    flowc_span_int32_t span = {words + offset, len};
    printf("case|%" PRId32 "|%" PRId32 "|%" PRId32 "\n", offset, len, fill);
    snapshot("before", 0, words);
    int32_t sum = flow_export_sum_span(span);
    snapshot("pre-sum", sum, words);
#ifdef INCLUSIVE_CONTROL
    // The extra word is a live sentinel in all four backing arrays.
    flowc_span_int32_t inclusive = {span.data, span.len + 1};
    flow_export_fill_span(inclusive, fill);
#else
    flow_export_fill_span(span, fill);
#endif
    snapshot("post-fill", fill, words);
    sum = flow_export_sum_span(span);
    snapshot("post-sum", sum, words);
}

int main(void) {
    puts("span-frame-v1|c");
    observe(3, 0, 23);
    observe(4, 1, -13);
    observe(3, 2, 29);
    observe(1, 4, 7);
    puts("end|c");
    return 0;
}
