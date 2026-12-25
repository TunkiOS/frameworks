/* Function-like macros of <alloca.h>. They are here, after the
 * declarations, because the header declares the function alloca and then
 * removes any earlier macro of that name. */
#ifndef _SYSROOT_INLINES_ALLOCA_H_
#define _SYSROOT_INLINES_ALLOCA_H_

/* Space in the caller's stack frame, released when the caller returns:
 * only the compiler can provide it. */
#if __has_feature(bounds_safety)
/* Under bounds checking the result also carries the size asked for. */
#define __alloca(size) __extension__({ \
    __SIZE_TYPE__ __sysroot_size = (size); \
    __unsafe_forge_bidi_indexable(void *, __builtin_alloca(__sysroot_size), __sysroot_size); \
})
#else
#define __alloca(size) __builtin_alloca(size)
#endif
#define alloca(size) __alloca(size)

#endif
