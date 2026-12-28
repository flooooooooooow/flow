/* The standalone legacy check still links the fixture's original main.
 * This observer links against a separate object that renames only main. */
#include <fenv.h>
#include <float.h>
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#if defined(__x86_64__) && defined(__SSE2__)
#include <xmmintrin.h>
#endif

extern float sum_f32(float *x, int32_t n);
extern float sum_f32_ordered(float *x, int32_t n);

static const uint32_t alphabet[] = {
    0x00000000, 0x80000000, /* signed zero */
    0x3f800000, 0xbf800000, /* one */
    0x4cbebc20, 0xccbebc20, /* 100,000,000 */
    0x33800000, 0xb3800000, /* half the upward ULP at one */
    0x00000001, 0x80000001, /* smallest subnormal */
    0x00800000, 0x80800000, /* smallest normal */
    0x007fffff, 0x807fffff, /* largest subnormal */
    0x7f7fffff, 0xff7fffff, /* largest finite */
    0x3f800001,             /* one with an odd significand */
};

static uint32_t bits(float f) {
    uint32_t result;
    memcpy(&result, &f, sizeof result);
    return result;
}

static float value(uint32_t pattern) {
    float f;
    memcpy(&f, &pattern, sizeof pattern);
    return f;
}

static int supported(void) {
#if defined(__x86_64__) && defined(__SSE2__) && !defined(__FAST_MATH__) && !__FINITE_MATH_ONLY__
    if (sizeof(float) != sizeof(uint32_t) || FLT_RADIX != 2 ||
        FLT_MANT_DIG != 24 || FLT_MAX_EXP != 128 || FLT_MIN_EXP != -125 ||
        FLT_EVAL_METHOD != 0 || fegetround() != FE_TONEAREST)
        return 0;

    /* MXCSR: round-to-nearest, FTZ and DAZ clear, exceptions masked. */
    if ((_mm_getcsr() & 0xffc0u) != 0x1f80u)
        return 0;

    volatile float one = value(0x3f800000);
    volatile float odd = value(0x3f800001);
    volatile float half = value(0x33800000);
    volatile float sub = value(0x00000001);
    volatile float normal = value(0x00800000);
    volatile float next_normal = value(0x00800001);
    return bits(1.0f) == 0x3f800000 && bits(-0.0f) == 0x80000000 &&
           bits(one + half) == 0x3f800000 && bits(odd + half) == 0x3f800002 &&
           bits(normal + sub) == 0x00800001 && bits(next_normal - normal) == 0x00000001;
#else
    return 0;
#endif
}

static void observe(unsigned id, int32_t n, const uint32_t input[3]) {
    float direct[3], ordered[3];
    for (int32_t i = 0; i < 3; ++i) {
        direct[i] = value(input[i]);
        ordered[i] = value(input[i]);
    }
    uint32_t a = bits(sum_f32(direct, n));
    uint32_t b = bits(sum_f32_ordered(ordered, n));
    printf("%u|%" PRId32 "|%08" PRIx32 "|%08" PRIx32 "|%08" PRIx32
           "|sum_f32=%08" PRIx32 "|sum_f32_ordered=%08" PRIx32 "\n",
           id, n, input[0], input[1], input[2], a, b);
}

int main(void) {
    if (!supported()) {
        fputs("requires x86-64 SSE2 binary32 RN-even with gradual underflow and masked exceptions\n", stderr);
        return 77;
    }
    puts("float-reduction-v1|x86-64-sse2");
    const uint32_t witness[3] = {0x4cbebc20, 0xccbebc20, 0x3f800000};
    observe(0, 3, witness);
    unsigned id = 1;
    const unsigned base = sizeof alphabet / sizeof alphabet[0];
    unsigned words = 1;
    for (int32_t n = 0; n <= 3; ++n, words *= base) {
        for (unsigned rank = 0; rank < words; ++rank) {
            uint32_t input[3] = {0, 0, 0};
            unsigned digits = rank;
            for (int32_t i = n; i > 0; --i) {
                input[i - 1] = alphabet[digits % base];
                digits /= base;
            }
            if (n == 3 && memcmp(input, witness, sizeof input) == 0)
                continue;
            observe(id++, n, input);
        }
    }
    /* Check the control state again before sealing the trace. */
    if (!supported())
        return EXIT_FAILURE;
    printf("end|%u|%u\n", id, id * 2);
    return fflush(stdout) == 0 && !ferror(stdout) ? EXIT_SUCCESS : EXIT_FAILURE;
}
