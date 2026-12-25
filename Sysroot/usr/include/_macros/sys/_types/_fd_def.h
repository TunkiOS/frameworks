/* Function-like macros of <sys/_types/_fd_def.h>: the operations on a
 * descriptor set that select(2) documents, under reserved names. */
#ifndef _SYSROOT_MACROS_SYS__TYPES__FD_DEF_H_
#define _SYSROOT_MACROS_SYS__TYPES__FD_DEF_H_

/* How many units of y it takes to hold x: the quotient, and one more for
 * a remainder. Adding nothing to x keeps large values from overflowing. */
#define __DARWIN_howmany(x, y) ((x) / (y) + ((x) % (y) != 0))

/* Add, remove and test one descriptor: the functions in _inlines. */
#define __DARWIN_FD_SET(n, p) __darwin_fd_set((n), (p))
#define __DARWIN_FD_CLR(n, p) __darwin_fd_clr((n), (p))
#define __DARWIN_FD_ISSET(n, p) __darwin_fd_isset((n), (p))

/* Empty a set; copy set f over set t. */
#define __DARWIN_FD_ZERO(p) ((void)__builtin_memset((p), 0, sizeof(*(p))))
#define __DARWIN_FD_COPY(f, t) ((void)__builtin_memcpy((t), (f), sizeof(*(f))))

#endif
