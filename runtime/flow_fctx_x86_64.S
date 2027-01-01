/* x86_64 fiber context switch — Darwin (_prefix) and Linux ELF */
#if defined(__APPLE__)
#define SYM(x) _##x
#else
#define SYM(x) x
#endif

#if defined(_WIN32)

/* Win64: rcx=old, rdx=new. rbx rbp rdi rsi r12-r15, xmm6-xmm15, MXCSR, the
 * x87 control word and the TEB stack bounds belong to the context. The
 * frame is described in flow_fctx_init.c. */
.text
.p2align 4
.globl flow_fctx_swap
flow_fctx_swap:
    pushq %rbp
    pushq %rbx
    pushq %rdi
    pushq %rsi
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    pushq %gs:0x8       /* StackBase */
    pushq %gs:0x10      /* StackLimit */
    pushq %gs:0x1478    /* DeallocationStack */
    subq $176, %rsp
    movaps %xmm6, 0(%rsp)
    movaps %xmm7, 16(%rsp)
    movaps %xmm8, 32(%rsp)
    movaps %xmm9, 48(%rsp)
    movaps %xmm10, 64(%rsp)
    movaps %xmm11, 80(%rsp)
    movaps %xmm12, 96(%rsp)
    movaps %xmm13, 112(%rsp)
    movaps %xmm14, 128(%rsp)
    movaps %xmm15, 144(%rsp)
    stmxcsr 160(%rsp)
    fnstcw 164(%rsp)
    movq %rsp, (%rcx)
    movq (%rdx), %rsp
    movaps 0(%rsp), %xmm6
    movaps 16(%rsp), %xmm7
    movaps 32(%rsp), %xmm8
    movaps 48(%rsp), %xmm9
    movaps 64(%rsp), %xmm10
    movaps 80(%rsp), %xmm11
    movaps 96(%rsp), %xmm12
    movaps 112(%rsp), %xmm13
    movaps 128(%rsp), %xmm14
    movaps 144(%rsp), %xmm15
    ldmxcsr 160(%rsp)
    fldcw 164(%rsp)
    addq $176, %rsp
    popq %gs:0x1478
    popq %gs:0x10
    popq %gs:0x8
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rsi
    popq %rdi
    popq %rbx
    popq %rbp
    ret

/* First swap-in: r12 = arg, r13 = fn, rsp 16-byte aligned. */
.globl flow_fctx_bootstrap
flow_fctx_bootstrap:
    subq $32, %rsp      /* shadow space */
    movq %r12, %rcx
    callq *%r13
    callq flow_fiber_asm_done
    ud2

#else

.text
.align 4

/* void flow_fctx_swap(flow_fctx *old, flow_fctx *new)
 * SysV/Darwin: rdi=old, rsi=new
 * Stack layout (64 bytes, 16-aligned):
 *   0: rbx  8: rbp  16: r12  24: r13  32: r14  40: r15  48: rip
 *   (56: pad)
 */
.globl SYM(flow_fctx_swap)
SYM(flow_fctx_swap):
    pushq %rbp
    movq %rsp, %rbp
    /* save callee-saved; return address already on stack from call */
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    /* stack now: r15,r14,r13,r12,rbx,rbp,ret */
    movq %rsp, (%rdi)
    movq (%rsi), %rsp
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    popq %rbp
    ret

.globl SYM(flow_fctx_bootstrap)
SYM(flow_fctx_bootstrap):
#if defined(__APPLE__)
    /* Darwin: arg in r12 (we stash), fn in r13 */
    movq %r12, %rdi
    callq *%r13
#else
    movq %r12, %rdi
    callq *%r13
#endif
    jmp SYM(flow_fiber_asm_done)

#endif

#if defined(__APPLE__)
.subsections_via_symbols
#endif

#if defined(__linux__)
/* ELF object must explicitly declare that no executable stack is required. */
.section .note.GNU-stack,"",@progbits
#endif
