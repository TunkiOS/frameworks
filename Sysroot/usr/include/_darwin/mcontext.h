/*
 * The registers of an interrupted thread, for <sys/ucontext.h> and
 * <mach/thread_status.h>: what a signal handler finds, and what Mach reads
 * of another thread. The kernel lays these out; the names of the registers
 * are the architecture's.
 */
#ifndef _SYSROOT_MCONTEXT_H
#define _SYSROOT_MCONTEXT_H

#include <_darwin/types.h>

#if defined(__arm64__)

/* The fault: its address and syndrome. */
struct __darwin_arm_exception_state64 {
    __uint64_t __far;
    __uint32_t __esr;
    __uint32_t __exception;
};

/* The general registers. Where pointers are signed (arm64e), those that hold
 * one are opaque, and the macro says so. */
struct __darwin_arm_thread_state64 {
    __uint64_t __x[29];
#if __has_feature(ptrauth_calls)
#define __DARWIN_OPAQUE_ARM_THREAD_STATE64 1
    void *__opaque_fp, *__opaque_lr, *__opaque_sp, *__opaque_pc;
    __uint32_t __cpsr;
    __uint32_t __opaque_flags;
#else
#define __DARWIN_OPAQUE_ARM_THREAD_STATE64 0
    __uint64_t __fp, __lr, __sp, __pc;
    __uint32_t __cpsr;
    __uint32_t __pad;
#endif
};

/* The vector registers. */
struct __darwin_arm_neon_state64 {
    __uint128_t __v[32];
    __uint32_t __fpsr, __fpcr;
};

#elif defined(__x86_64__)

/* The fault: which trap, on which processor, and the address. */
struct __darwin_x86_exception_state64 {
    __uint16_t __trapno;
    __uint16_t __cpu;
    __uint32_t __err;
    __uint64_t __faultvaddr;
};

/* The general registers. */
struct __darwin_x86_thread_state64 {
    __uint64_t __rax, __rbx, __rcx, __rdx;
    __uint64_t __rdi, __rsi, __rbp, __rsp;
    __uint64_t __r8, __r9, __r10, __r11, __r12, __r13, __r14, __r15;
    __uint64_t __rip, __rflags;
    __uint64_t __cs, __fs, __gs;
};

/* The x87 control and status words, bit by bit. */
struct __darwin_fp_control {
    unsigned short __invalid : 1, __denorm : 1, __zdiv : 1, __ovrfl : 1, __undfl : 1, __precis : 1, : 2;
    unsigned short __pc : 2, __rc : 2, : 1, : 3;
};
struct __darwin_fp_status {
    unsigned short __invalid : 1, __denorm : 1, __zdiv : 1, __ovrfl : 1, __undfl : 1, __precis : 1;
    unsigned short __stkflt : 1, __errsumm : 1;
    unsigned short __c0 : 1, __c1 : 1, __c2 : 1, __tos : 3, __c3 : 1, __busy : 1;
};

/* An x87 or MMX register, and an SSE one. */
struct __darwin_mmst_reg {
    char __mmst_reg[10];
    char __mmst_rsrv[6];
};
struct __darwin_xmm_reg {
    char __xmm_reg[16];
};

/* The floating-point state as FXSAVE writes it, after two words. */
struct __darwin_x86_float_state64 {
    int __fpu_reserved[2];
    struct __darwin_fp_control __fpu_fcw;
    struct __darwin_fp_status __fpu_fsw;
    __uint8_t __fpu_ftw, __fpu_rsrv1;
    __uint16_t __fpu_fop;
    __uint32_t __fpu_ip;
    __uint16_t __fpu_cs, __fpu_rsrv2;
    __uint32_t __fpu_dp;
    __uint16_t __fpu_ds, __fpu_rsrv3;
    __uint32_t __fpu_mxcsr, __fpu_mxcsrmask;
    struct __darwin_mmst_reg __fpu_stmm0, __fpu_stmm1, __fpu_stmm2, __fpu_stmm3;
    struct __darwin_mmst_reg __fpu_stmm4, __fpu_stmm5, __fpu_stmm6, __fpu_stmm7;
    struct __darwin_xmm_reg __fpu_xmm0, __fpu_xmm1, __fpu_xmm2, __fpu_xmm3;
    struct __darwin_xmm_reg __fpu_xmm4, __fpu_xmm5, __fpu_xmm6, __fpu_xmm7;
    struct __darwin_xmm_reg __fpu_xmm8, __fpu_xmm9, __fpu_xmm10, __fpu_xmm11;
    struct __darwin_xmm_reg __fpu_xmm12, __fpu_xmm13, __fpu_xmm14, __fpu_xmm15;
    char __fpu_rsrv4[96];
    int __fpu_reserved1;
};

#endif

#endif
