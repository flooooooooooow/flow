#include <inttypes.h>
#include <stdio.h>

#include "flow_ffi_buffer.h"

enum fault {
    MISSING_HAVE, MISSING_WANT, NULL_DATA, NEGATIVE_LEN, ZERO_SIZE,
    BAD_ALIGNMENT, MISALIGNED_DATA, NON_UNIT_STRIDE, DIFFERENT_SIZE
};

struct storage {
    _Alignas(8) uint32_t seed[4];
    _Alignas(8) uint32_t rejected[8];
    _Alignas(8) uint64_t retry[4];
    _Alignas(8) uint32_t decoy[4];
    unsigned char tokens[6];
};

typedef int32_t (*own_call)(FlowFfiBuffer *, void *, int64_t, const FlowFfiLayout *,
                            const FlowFfiLayout *, void *, void *);

#ifdef PAIRED_TRACE
int32_t flow_export_checked_own_abi_version(void);
int32_t flow_export_checked_own_observe(void *, void *, int64_t,
    int64_t, int64_t, int32_t, int32_t, int64_t, int64_t, int32_t, int32_t, void *, void *);

void record_flow_buffer(void *out, void *data, int64_t len, int64_t size,
                        int32_t align, int32_t ownership, void *dealloc, void *ctx) {
    FlowFfiBuffer *buf = out;
    *buf = (FlowFfiBuffer){data, len, size, align, ownership, dealloc, ctx};
}

static int32_t flow_own(FlowFfiBuffer *out, void *data, int64_t len,
                        const FlowFfiLayout *have, const FlowFfiLayout *want,
                        void *dealloc, void *ctx) {
    return flow_export_checked_own_observe(out, data, len,
        have->item_size, have->stride, have->item_align, have->reserved,
        want->item_size, want->stride, want->item_align, want->reserved, dealloc, ctx);
}
#endif

static void print_pointer(const void *p) {
    printf("|%" PRIxPTR, p == NULL ? (uintptr_t)0 : (uintptr_t)p);
}

static void print_layout(const FlowFfiLayout *layout) {
    if (layout == NULL) {
        printf("|missing");
        return;
    }
    printf("|%" PRId64 ",%" PRId64 ",%" PRId32 ",%" PRId32,
           layout->item_size, layout->stride, layout->item_align, layout->reserved);
}

static void observe(own_call own, FlowFfiBuffer *out, const char *phase, void *data, int64_t len,
                    const FlowFfiLayout *have, const FlowFfiLayout *want,
                    void *dealloc, void *ctx, const struct storage *storage) {
    const int32_t status = own(out, data, len, have, want, dealloc, ctx);
    printf("call|%s", phase);
    print_pointer(data);
    printf("|%" PRId64, len);
    print_layout(have);
    print_layout(want);
    print_pointer(dealloc);
    print_pointer(ctx);
    printf("|%" PRId32, status);

    print_pointer(out->data);
    printf("|%" PRId64 "|%" PRId64 "|%" PRId32 "|%" PRId32,
           out->len, out->item_size, out->item_align, out->ownership);
    print_pointer(out->dealloc);
    print_pointer(out->dealloc_ctx);

    /* Read the live fixture objects even if the returned pointer is wrong. */
    for (size_t i = 0; i < 4; ++i) {
        printf("|%" PRIu32, storage->seed[i]);
    }
    /* Cover all 32 bytes, including the strided and wide layouts and the
     * last byte of the misaligned four-cell range starting at byte 1. */
    for (size_t i = 0; i < sizeof(storage->rejected) / sizeof(storage->rejected[0]); ++i) {
        printf("|%" PRIu32, storage->rejected[i]);
    }
    for (size_t i = 0; i < 4; ++i) {
        printf("|%" PRIu64, storage->retry[i]);
    }
    for (size_t i = 0; i < 4; ++i) {
        printf("|%" PRIu32, storage->decoy[i]);
    }
    puts("");
}

static void run_trace(enum fault fault, const char *name) {
    const struct storage initial = {
        .seed = {11, 22, 33, 44},
        .rejected = {
            0x01020304, 0x11121314, 0x21222324, 0x31323334,
            0x41424344, 0x51525354, 0x61626364, 0x71727374,
        },
        .retry = {101, 202, 303, 404},
        .decoy = {11, 22, 33, 44},
    };
    struct storage storage = initial;
    unsigned char *misaligned = (unsigned char *)storage.rejected + 1;
    printf("case|%s", name);
    print_pointer(storage.seed);
    print_pointer(storage.rejected);
    print_pointer(storage.retry);
    print_pointer(storage.decoy);
    print_pointer(misaligned);
    for (size_t i = 0; i < sizeof(storage.tokens); ++i) {
        print_pointer(&storage.tokens[i]);
    }
    puts("");

    const FlowFfiLayout i32_layout = {4, 4, 4, 0};
    const FlowFfiLayout i64_layout = {8, 8, 8, 0};
    FlowFfiLayout have = i32_layout;
    FlowFfiLayout want = i32_layout;
    const FlowFfiLayout *have_arg = &have;
    const FlowFfiLayout *want_arg = &want;
    void *data = storage.rejected;
    int64_t len = 4;
    switch (fault) {
        case MISSING_HAVE: have_arg = NULL; break;
        case MISSING_WANT: want_arg = NULL; break;
        case NULL_DATA: data = NULL; break;
        case NEGATIVE_LEN: len = -1; break;
        case ZERO_SIZE:
            have.item_size = have.stride = 0;
            want.item_size = want.stride = 0;
            break;
        case BAD_ALIGNMENT: have.item_align = 3; break;
        case MISALIGNED_DATA: data = misaligned; break;
        case NON_UNIT_STRIDE: have.stride = 8; break;
        case DIFFERENT_SIZE: have.item_size = have.stride = 8; break;
    }
    /* Both lanes use exactly the same live allocations and call arguments.
     * Reset bytes and the output slot before starting the next lane. */
#ifdef PAIRED_TRACE
    const own_call lanes[] = {flow_ffi_buffer_try_own, flow_own};
#else
    const own_call lanes[] = {flow_ffi_buffer_try_own};
#endif
    for (size_t lane = 0; lane < sizeof(lanes) / sizeof(lanes[0]); ++lane) {
#ifdef PAIRED_TRACE
        puts(lane == 0 ? "lane|c" : "lane|flow");
#endif
        storage = initial;
        FlowFfiBuffer out = {0};
        /* The deallocator and context arguments are inert live object addresses. */
        observe(lanes[lane], &out, "seed", storage.seed, 4, &i32_layout, &i32_layout,
                &storage.tokens[0], &storage.tokens[1], &storage);
        observe(lanes[lane], &out, "reject", data, len, have_arg, want_arg,
                &storage.tokens[2], &storage.tokens[3], &storage);
        observe(lanes[lane], &out, "retry", storage.retry, 4, &i64_layout, &i64_layout,
                &storage.tokens[4], &storage.tokens[5], &storage);
    }
}

int main(int argc, char **argv) {
    if (argc != 2 || freopen(argv[1], "wb", stdout) == NULL) {
        return 1;
    }
#ifdef PAIRED_TRACE
    printf("flow-ffi-checked-own-v1|%d|%d\n", FLOW_FFI_BUFFER_ABI_VERSION,
           flow_export_checked_own_abi_version());
#else
    printf("flow-ffi-owned-handoff-v1|%d\n", FLOW_FFI_BUFFER_ABI_VERSION);
    run_trace(MISSING_HAVE, "missing-have");
    run_trace(MISSING_WANT, "missing-want");
#endif
    run_trace(NULL_DATA, "null-data");
    run_trace(NEGATIVE_LEN, "negative-len");
    run_trace(ZERO_SIZE, "zero-size");
    run_trace(BAD_ALIGNMENT, "bad-alignment");
    run_trace(MISALIGNED_DATA, "misaligned-data");
    run_trace(NON_UNIT_STRIDE, "non-unit-stride");
    run_trace(DIFFERENT_SIZE, "different-size");
#ifdef PAIRED_TRACE
    puts("end|7|42");
#else
    puts("end|9|27");
#endif
    return fflush(stdout) == 0 && !ferror(stdout) ? 0 : 1;
}
