/* Function-like macros of <i386/_param.h>: rounding up to a storage
 * alignment. */
#ifndef _SYSROOT_MACROS_I386__PARAM_H_
#define _SYSROOT_MACROS_I386__PARAM_H_

/* Round p up to a multiple of the size of size_t, or of a 32-bit word. */
#define __sysroot_round_up(p, mask) \
    (((__darwin_size_t)(p) + (mask)) & ~(__darwin_size_t)(mask))
#define __DARWIN_ALIGN(p) __sysroot_round_up(p, __DARWIN_ALIGNBYTES)
#define __DARWIN_ALIGN32(p) __sysroot_round_up(p, __DARWIN_ALIGNBYTES32)

#endif
