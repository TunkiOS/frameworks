/* Inline function and function-like macros of <signal.h>: signal sets, one
 * bit a signal. The macros are here because the header first declares
 * functions of the same names. */
#ifndef _SYSROOT_INLINES_SIGNAL_H_
#define _SYSROOT_INLINES_SIGNAL_H_

__BEGIN_DECLS

/* The bit of signal __signo, which counts from 1; none for no signal. */
__header_always_inline unsigned int
__sigbits(int __signo)
{
    if (__signo < 1 || __signo > __DARWIN_NSIG)
        return 0;
    return 1U << (__signo - 1);
}

__END_DECLS

#define sigaddset(set, signo) (*(set) |= __sigbits(signo), 0)
#define sigdelset(set, signo) (*(set) &= ~__sigbits(signo), 0)
#define sigismember(set, signo) ((*(set) & __sigbits(signo)) != 0)
#define sigemptyset(set) (*(set) = 0, 0)
#define sigfillset(set) (*(set) = ~(sigset_t)0, 0)

#endif
