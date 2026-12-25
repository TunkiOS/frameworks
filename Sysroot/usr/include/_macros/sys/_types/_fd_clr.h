/* Function-like macro of <sys/_types/_fd_clr.h>: select(2)'s FD_CLR. */
#ifndef _SYSROOT_MACROS_SYS__TYPES__FD_CLR_H_
#define _SYSROOT_MACROS_SYS__TYPES__FD_CLR_H_

/* Remove descriptor n from the set at p. */
#define FD_CLR(n, p) __DARWIN_FD_CLR(n, p)

#endif
