/* Function-like macro of <sys/_types/_fd_isset.h>: select(2)'s FD_ISSET. */
#ifndef _SYSROOT_MACROS_SYS__TYPES__FD_ISSET_H_
#define _SYSROOT_MACROS_SYS__TYPES__FD_ISSET_H_

/* Nonzero when descriptor n is in the set at p. */
#define FD_ISSET(n, p) __DARWIN_FD_ISSET(n, p)

#endif
