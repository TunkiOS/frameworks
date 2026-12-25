/* Function-like macro of <sys/_types/_fd_set.h>: select(2)'s FD_SET. */
#ifndef _SYSROOT_MACROS_SYS__TYPES__FD_SET_H_
#define _SYSROOT_MACROS_SYS__TYPES__FD_SET_H_

/* Add descriptor n to the set at p. */
#define FD_SET(n, p) __DARWIN_FD_SET(n, p)

#endif
