/* Tiny C host for Stage-A-emitted flowc frontend.
 *
 * Usage: stage_a_driver <in.flow> <out.c>
 *
 * Reads source with libc, calls flowc_parse_program + flowc_cgen_emit from
 * compiler/build/flowc_frontend.o, writes emitted C.
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "flowc_frontend.h"

enum {
    FLOWC_SRC_CAP = 1048576,
    FLOWC_OUT_CAP = 4194304,
    FLOWC_AST_CAP = 262144
};

static int write_file(const char *path, const uint8_t *buf, int32_t n) {
    FILE *fp = fopen(path, "wb");
    if (fp == NULL) {
        return -1;
    }
    size_t w = fwrite(buf, 1, (size_t)n, fp);
    if (fclose(fp) != 0 || (int32_t)w != n) {
        return -1;
    }
    return 0;
}

int main(int argc, char **argv) {
    if (argc != 3) {
        fprintf(stderr, "usage: %s <in.flow> <out.c>\n", argv[0]);
        return 2;
    }

    int32_t src_cap = flowc_src_cap(argv[1], FLOWC_SRC_CAP);
    uint8_t *src = (uint8_t *)malloc((size_t)src_cap);
    if (src == NULL) {
        fprintf(stderr, "stage_a_driver: malloc src failed\n");
        return 1;
    }
    memset(src, 0, (size_t)src_cap);

    /* Read and expand the module as driver.flow does, so both hosts give the
     * same C. */
    flowc_program_begin(argv[1]);
    int32_t nsrc = flowc_read_module(argv[1], src, src_cap - 1);
    if (nsrc > 0) {
        nsrc = flowc_expand_module_in_place(argv[1], src, nsrc, src_cap - 1);
    }
    if (nsrc <= 0) {
        fprintf(stderr, "stage_a_driver: read '%s' failed\n", argv[1]);
        free(src);
        return 1;
    }

    /* Parser / AstArena layouts must match Stage-A emit (see flowc_frontend.h). */
    Parser p = flowc_parser_new(src, nsrc, flowc_ast_cap(nsrc, FLOWC_AST_CAP));
    int32_t root = flowc_parse_program(&p);
    if (root < 0 || p.err != 0) {
        fprintf(stderr, "stage_a_driver: parse failed (err=%d cur.start=%d arena_len=%d)\n",
                p.err, p.cur.start, p.arena.len);
        flowc_parser_free(p);
        free(src);
        return 1;
    }

    /* So flowc_typecheck can print the input path in diagnostics. */
    setenv("FLOWC_IN", argv[1], 1);

    /* Stage-A typecheck ON by default (same as Flow driver / main emit path).
     * Opt-out: FLOWC_TYPECHECK=0 or FLOWC_NO_TYPECHECK=1. */
    {
        int want_tc = 1;
        const char *no_tc = getenv("FLOWC_NO_TYPECHECK");
        if (no_tc != NULL && no_tc[0] != '\0') {
            want_tc = 0;
        } else {
            const char *tc = getenv("FLOWC_TYPECHECK");
            if (tc != NULL && tc[0] == '0' && tc[1] == '\0') {
                want_tc = 0;
            }
        }
        if (want_tc) {
            int32_t tc_errs = flowc_typecheck(p.arena, root, src);
            if (tc_errs > 0) {
                fprintf(stderr, "stage_a_driver: typecheck failed (tc_errs=%d)\n", tc_errs);
                flowc_parser_free(p);
                free(src);
                return 1;
            }
        }
    }

    uint8_t *out = (uint8_t *)malloc(FLOWC_OUT_CAP);
    if (out == NULL) {
        fprintf(stderr, "stage_a_driver: malloc out failed\n");
        flowc_parser_free(p);
        free(src);
        return 1;
    }
    memset(out, 0, FLOWC_OUT_CAP);

    /* AstArena is passed by value (pointer + len/cap); matches flowc_cgen_emit. */
    int32_t nout = flowc_cgen_emit(p.arena, root, src, out, FLOWC_OUT_CAP);
    if (nout <= 0) {
        fprintf(stderr, "stage_a_driver: cgen failed\n");
        free(out);
        flowc_parser_free(p);
        free(src);
        return 1;
    }

    if (write_file(argv[2], out, nout) != 0) {
        fprintf(stderr, "stage_a_driver: write '%s' failed\n", argv[2]);
        free(out);
        flowc_parser_free(p);
        free(src);
        return 1;
    }

    free(out);
    flowc_parser_free(p);
    free(src);
    return 0;
}
