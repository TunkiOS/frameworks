/* Function-like macros of <sys/param.h>: BSD arithmetic helpers. */
#ifndef _SYSROOT_MACROS_SYS_PARAM_H_
#define _SYSROOT_MACROS_SYS_PARAM_H_

/* Clusters of memory pages: whether address x starts one, the first page
 * of page i's cluster, and i rounded up to a whole cluster. */
#define claligned(x) (((int)(x) & CLOFSET) == 0)
#define clbase(i) ((i) - (i) % CLSIZE)
#define clrnd(i) clbase((i) + CLSIZE - 1)

/* Bit i of the array of bytes at a: set it, clear it, test it. */
#define __sysroot_bit(i) (1 << ((i) % NBBY))
#define __sysroot_bitbyte(a, i) (((unsigned char *)(a))[(i) / NBBY])
#define setbit(a, i) (__sysroot_bitbyte(a, i) |= __sysroot_bit(i))
#define clrbit(a, i) (__sysroot_bitbyte(a, i) &= ~__sysroot_bit(i))
#define isset(a, i) (((const unsigned char *)(a))[(i) / NBBY] & __sysroot_bit(i))
#define isclr(a, i) (!isset(a, i))

/* x rounded up to a multiple of y, and whether x has at most one bit set. */
#define roundup(x, y) ((x) + ((y) - (x) % (y)) % (y))
#define powerof2(x) (((x) & ((x) - 1)) == 0)

/* The smaller and the larger of two values. A program's own definition
 * made before this header stays. */
#ifndef MIN
#define MIN(a, b) ((b) < (a) ? (b) : (a))
#endif
#ifndef MAX
#define MAX(a, b) ((a) < (b) ? (b) : (a))
#endif

#endif
