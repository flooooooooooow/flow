/* Typed and pasted text, as every gfx backend queues it for
 * flow_gfx_text_input: UTF-8, printable characters, and 8 for backspace.
 * A key that types nothing (an arrow, a function key, Return, Tab) is left
 * out. In pasted text a newline or a tab becomes a space. A character that
 * does not fit is dropped whole. */
#ifndef FLOW_GFX_TEXT_QUEUE_H
#define FLOW_GFX_TEXT_QUEUE_H

#include <stdint.h>
#include <string.h>

#define FLOW_GFX_TEXT_CAP 4096

typedef struct {
    int32_t len;
    unsigned char bytes[FLOW_GFX_TEXT_CAP];
} FlowGfxText;

/* Bytes in the character that starts with c, or 0 for a byte that starts
 * none. */
static int flow_gfx_text_size(unsigned char c) {
    if (c < 0x80) return 1;
    if (c >= 0xC2 && c <= 0xDF) return 2;
    if (c >= 0xE0 && c <= 0xEF) return 3;
    if (c >= 0xF0 && c <= 0xF4) return 4;
    return 0;
}

static inline void flow_gfx_text_push(FlowGfxText *q, const char *utf8, int pasted) {
    const unsigned char *p = (const unsigned char *)utf8;
    if (!q || !p) return;
    while (*p) {
        int n = flow_gfx_text_size(*p);
        if (n == 0) { p++; continue; }
        for (int k = 1; k < n; k++) {
            if ((p[k] & 0xC0) != 0x80) { n = 0; break; }
        }
        if (n == 0) { p++; continue; }
        unsigned char c = *p;
        int keep = 1;
        if (n == 1) {
            if (pasted && (c == '\n' || c == '\t')) c = ' ';
            else if (!pasted && (c == 8 || c == 127)) c = 8;
            else if (c < 32 || c == 127) keep = 0;
        } else if (n == 3 && c == 0xEF && p[1] >= 0x9C && p[1] <= 0xA3) {
            keep = 0; /* U+F700 to U+F8FF: the function keys of AppKit */
        }
        if (keep && q->len + n <= FLOW_GFX_TEXT_CAP) {
            q->bytes[q->len] = c;
            memcpy(q->bytes + q->len + 1, p + 1, (size_t)(n - 1));
            q->len += n;
        }
        p += n;
    }
}

/* Move whole characters, up to cap bytes, into out. The number of bytes. */
static inline int32_t flow_gfx_text_take(FlowGfxText *q, unsigned char *out, int32_t cap) {
    if (!q || !out || cap <= 0) return 0;
    int32_t n = 0;
    while (n < q->len) {
        int size = flow_gfx_text_size(q->bytes[n]);
        if (size == 0) size = 1;
        if (n + size > cap) break;
        n += size;
    }
    memcpy(out, q->bytes, (size_t)n);
    memmove(q->bytes, q->bytes + n, (size_t)(q->len - n));
    q->len -= n;
    return n;
}

#endif
