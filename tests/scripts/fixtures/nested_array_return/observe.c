/* Include the emitted fixture to observe its internal aggregate returns in
 * the same translation unit. Its original main is exercised separately. */
#include <inttypes.h>
#include <stdio.h>

#define main nested_array_fixture_main
#include "nested.c"
#undef main

_Static_assert(sizeof(((__flowc_arr_i32_3_4){0}).v) ==
               sizeof(int32_t[4][3]), "expected four rows");
_Static_assert(sizeof(((__flowc_arr_i32_3_4){0}).v[0]) ==
               sizeof(int32_t[3]), "expected three columns");
_Static_assert(_Generic(((__flowc_arr_i32_3_4){0}).v[0][0],
                        int32_t: 1, default: 0), "expected i32 cells");

static void observe(int32_t root, const char *name, __flowc_arr_i32_3_4 value)
{
    for (int row = 0; row < 4; ++row) {
        for (int column = 0; column < 3; ++column) {
            printf("cell|%" PRId32 "|%s|%d|%d|%" PRId32 "\n",
                   root, name, row, column, value.v[row][column]);
        }
    }
}

static void observe_root(int32_t root)
{
    observe(root, "build", build(root));
    observe(root, "from_rows", from_rows(root));
}

int main(int argc, char **argv)
{
    if (argc != 2 || freopen(argv[1], "wb", stdout) == NULL) {
        return 1;
    }
    puts("flow-nested-array-return|1");
    observe_root(1);
    for (int32_t root = -32; root < 32; ++root) {
        if (root != 1) {
            observe_root(root);
        }
    }
    puts("end|128|512|1536");
    return fflush(stdout) == EOF || ferror(stdout);
}
