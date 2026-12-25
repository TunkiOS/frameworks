/* Function-like macro of <sys/signal.h>: masks for the old BSD signal
 * calls. */
#ifndef _SYSROOT_MACROS_SYS_SIGNAL_H_
#define _SYSROOT_MACROS_SYS_SIGNAL_H_

/* The mask bit of signal m (man 2 sigsetmask). */
#define sigmask(m) (1 << ((m) - 1))

#endif
