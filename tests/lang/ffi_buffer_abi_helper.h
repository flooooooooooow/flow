/* C ABI helper for tests/lang/test_ffi_buffer.flow.
 * Includes the stable header so the structural test exercises the real
 * zero-copy helpers, not a second copy of the rules.
 */
#pragma once
#include "../../runtime/flow_ffi_buffer.h"

static inline int64_t flow_ffi_test_borrow_addr(
    void *data,
    int64_t len,
    int64_t item_size,
    int32_t item_align
) {
    FlowFfiLayout have;
    FlowFfiLayout want;
    FlowFfiBuffer buf;
    int32_t st;

    have.item_size = item_size;
    have.stride = item_size;
    have.item_align = item_align;
    have.reserved = 0;
    want = have;
    st = flow_ffi_buffer_try_borrow(&buf, data, len, &have, &want);
    if (st != FLOW_FFI_OK) {
        return 0;
    }
    return (int64_t)(uintptr_t)buf.data;
}

static inline int32_t flow_ffi_test_borrow_status(
    void *data,
    int64_t len,
    int64_t have_size,
    int64_t have_stride,
    int32_t have_align,
    int64_t want_size,
    int64_t want_stride,
    int32_t want_align
) {
    FlowFfiLayout have;
    FlowFfiLayout want;
    FlowFfiBuffer buf;

    have.item_size = have_size;
    have.stride = have_stride;
    have.item_align = have_align;
    have.reserved = 0;
    want.item_size = want_size;
    want.stride = want_stride;
    want.item_align = want_align;
    want.reserved = 0;
    return flow_ffi_buffer_try_borrow(&buf, data, len, &have, &want);
}

/* ABI v1 witness for one live, aligned i32[4] and one invalid stride. */
static inline int32_t flow_ffi_test_borrow_clears_owned_output(void) {
    _Alignas(4) int32_t cells[4] = {11, -22, 33, -44};
    const FlowFfiLayout want = {.item_size = 4, .stride = 4, .item_align = 4, .reserved = 0};
    FlowFfiLayout have = want;
    FlowFfiBuffer out = {0};
    int32_t dealloc_token = 0;
    int32_t ctx_token = 0;

    /* The two live addresses serve as opaque metadata. The fixture only
     * observes the descriptor and never invokes a deallocator. */
    int32_t status = flow_ffi_buffer_try_own(&out, cells, 4, &have, &want,
                                            &dealloc_token, &ctx_token);
    if (status != FLOW_FFI_OK || out.data != cells || out.len != 4 ||
        out.item_size != 4 || out.item_align != 4 || out.ownership != FLOW_FFI_OWN_OWNED ||
        out.dealloc != &dealloc_token || out.dealloc_ctx != &ctx_token) {
        return 1;
    }

    have.stride = 8;
    status = flow_ffi_buffer_try_borrow(&out, cells, 4, &have, &want);
    if (status != FLOW_FFI_ERR_STRIDE) {
        return 2;
    }
    /* Check every field directly so a correct status cannot hide stale metadata. */
    if (out.data != NULL || out.len != 0 || out.item_size != 0 || out.item_align != 0 ||
        out.ownership != FLOW_FFI_OWN_BORROWED || out.dealloc != NULL || out.dealloc_ctx != NULL) {
        return 3;
    }
    if (cells[0] != 11 || cells[1] != -22 || cells[2] != 33 || cells[3] != -44) {
        return 4;
    }

    status = flow_ffi_buffer_try_borrow(&out, cells, 4, &want, &want);
    if (status != FLOW_FFI_OK) {
        return 5;
    }
    if (out.data != cells) {
        return 6;
    }

    int32_t *view = out.data;
    view[1] = 77;
    if (cells[1] != 77) {
        return 7;
    }
    cells[2] = -88;
    if (view[2] != -88) {
        return 8;
    }
    return 0;
}
