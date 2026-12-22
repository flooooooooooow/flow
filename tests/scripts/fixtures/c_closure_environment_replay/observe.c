/* Call the actual generated fat pointers and inspect their emitted layouts. */
#define main closure_fixture_main
#include REPLAY_C
#undef main

#include <stdio.h>
#include <string.h>

enum { AFFINES = 12, COMPOSITIONS = AFFINES * AFFINES };
static const int32_t scales[] = {-2, 0, 1, 3};
static const int32_t biases[] = {-2, 0, 2};
static const int32_t inputs[] = {-4, -1, 0, 1, 4};
static const uint64_t left_guard = UINT64_C(0x89104a3bd30fd542);
static const uint64_t right_guard = UINT64_C(0xd7e260302f407c10);

typedef struct {
    uint64_t before;
    fn_i32__i32 values[AFFINES];
    uint64_t after;
} Affines;

typedef struct {
    uint64_t before;
    fn_i32__i32 values[COMPOSITIONS];
    uint64_t after;
} Compositions;

static int guards(const Affines *a, const Compositions *c) {
    return a->before == left_guard && a->after == right_guard &&
           c->before == left_guard && c->after == right_guard;
}

static int32_t affine_index(const Affines *a, fn_i32__i32 value) {
    for (int32_t i = 0; i < AFFINES; ++i)
        if (value.env == a->values[i].env && value.fn == a->values[i].fn)
            return i;
    return -1;
}

static int affine_shape(const Affines *a, int32_t i) {
    fn_i32__i32 fn = a->values[i];
    if (fn.fn != (int32_t (*)(void *, int32_t))__flowc_lambda_41 ||
        fn.env == NULL || (uintptr_t)fn.env % _Alignof(lambda_41_env) != 0)
        return 0;
    const lambda_41_env *env = fn.env;
    return env->scale == scales[i / 3] && env->bias == biases[i % 3];
}

static int composition_shape(const Affines *a, const Compositions *c, int32_t i) {
    fn_i32__i32 fn = c->values[i];
    if (fn.fn != (int32_t (*)(void *, int32_t))__flowc_lambda_20 ||
        fn.env == NULL || (uintptr_t)fn.env % _Alignof(lambda_20_env) != 0)
        return 0;
    const lambda_20_env *env = fn.env;
    return affine_index(a, env->outer) == i / AFFINES &&
           affine_index(a, env->inner) == i % AFFINES;
}

static int frame(FILE *trace, int32_t kind, int32_t a, int32_t b, int32_t c, int32_t d) {
    const int32_t row[] = {kind, a, b, c, d};
    return fwrite(row, sizeof(row[0]), 5, trace) == 5;
}

static int observe(FILE *trace) {
    Affines a = { .before = left_guard, .after = right_guard };
    Compositions c = { .before = left_guard, .after = right_guard };
    const void *envs[AFFINES + COMPOSITIONS];
    for (int32_t i = 0; i < AFFINES; ++i) {
        a.values[i] = affine(scales[i / 3], biases[i % 3]);
        envs[i] = a.values[i].env;
        if (!affine_shape(&a, i))
            return 0;
    }
    for (int32_t i = 0; i < COMPOSITIONS; ++i) {
        c.values[i] = compose(a.values[i / AFFINES], a.values[i % AFFINES]);
        envs[AFFINES + i] = c.values[i].env;
        if (!composition_shape(&a, &c, i))
            return 0;
    }
    /* No generated closure is called until all 156 environments exist. */
    for (int32_t i = 0; i < AFFINES + COMPOSITIONS; ++i)
        for (int32_t j = 0; j < i; ++j)
            if (envs[i] == envs[j])
                return 0;

    for (int32_t i = 0; i < AFFINES; ++i) {
        const lambda_41_env *env = a.values[i].env;
        if (!frame(trace, 0, i, env->scale, env->bias, 0))
            return 0;
    }
    for (int32_t i = 0; i < COMPOSITIONS; ++i) {
        const lambda_20_env *env = c.values[i].env;
        if (!frame(trace, 1, i / AFFINES, i % AFFINES,
                   affine_index(&a, env->outer), affine_index(&a, env->inner)))
            return 0;
    }
    for (int32_t i = 0; i < AFFINES; ++i) {
        for (int32_t j = 0; j < 5; ++j) {
            int32_t y = a.values[i].fn(a.values[i].env, inputs[j]);
            if (!guards(&a, &c) || !affine_shape(&a, i) ||
                !frame(trace, 2, i, -1, inputs[j], y))
                return 0;
        }
    }
    for (int32_t i = 0; i < COMPOSITIONS; ++i) {
        for (int32_t j = 0; j < 5; ++j) {
            int32_t y = c.values[i].fn(c.values[i].env, inputs[j]);
            if (!guards(&a, &c) || !composition_shape(&a, &c, i) ||
                !affine_shape(&a, i / AFFINES) || !affine_shape(&a, i % AFFINES) ||
                !frame(trace, 3, i / AFFINES, i % AFFINES, inputs[j], y))
                return 0;
        }
    }
    for (int32_t i = 0; i < AFFINES; ++i)
        if (envs[i] != a.values[i].env || !affine_shape(&a, i))
            return 0;
    for (int32_t i = 0; i < COMPOSITIONS; ++i)
        if (envs[AFFINES + i] != c.values[i].env || !composition_shape(&a, &c, i))
            return 0;
    return guards(&a, &c);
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
