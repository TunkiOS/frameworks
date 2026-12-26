/* What a signal handler with SA_SIGINFO gets as its third argument: the
 * state of the thread the signal interrupted. See sigaction(2). */
#ifndef _SYSROOT_SYS_UCONTEXT_H
#define _SYSROOT_SYS_UCONTEXT_H

#include <_darwin/mcontext.h>
#include <_darwin/sigstack.h>

typedef __darwin_sigset_t sigset_t;

/* The machine's registers: the fault, the general ones, and the vector or
 * floating-point ones. */
struct __darwin_mcontext64 {
#ifdef __arm64__
    struct __darwin_arm_exception_state64 __es;
    struct __darwin_arm_thread_state64 __ss;
    struct __darwin_arm_neon_state64 __ns;
#else
    struct __darwin_x86_exception_state64 __es;
    struct __darwin_x86_thread_state64 __ss;
    struct __darwin_x86_float_state64 __fs;
#endif
};
typedef struct __darwin_mcontext64 *mcontext_t;

/* A thread's state, enough to continue from: see getcontext(3) for the
 * members POSIX names. The machine's registers are held by address, with
 * their size. */
struct __darwin_ucontext {
    int uc_onstack;
    __darwin_sigset_t uc_sigmask;
    struct __darwin_sigaltstack uc_stack;
    struct __darwin_ucontext *uc_link;
    __darwin_size_t uc_mcsize;
    struct __darwin_mcontext64 *uc_mcontext;
};
typedef struct __darwin_ucontext ucontext_t;

#endif
