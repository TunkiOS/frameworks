/* Function-like macros of <_bounds.h>: the C library's pointer bounds
 * annotations, which are clang's -fbounds-safety ones (<ptrcheck.h>) and
 * therefore nothing when that feature is off. */
#ifndef _SYSROOT_MACROS__BOUNDS_H_
#define _SYSROOT_MACROS__BOUNDS_H_

/* The pointer has x elements, or x bytes; the _OR_NULL forms allow null. */
#define _LIBC_COUNT(x) __counted_by(x)
#define _LIBC_COUNT_OR_NULL(x) __counted_by_or_null(x)
#define _LIBC_SIZE(x) __sized_by(x)
#define _LIBC_SIZE_OR_NULL(x) __sized_by_or_null(x)

/* The pointer's range stops at pointer x. */
#define _LIBC_ENDED_BY(x) __ended_by(x)

/* From here on, an unannotated pointer in a declaration is to one object. */
#define _LIBC_SINGLE_BY_DEFAULT() __ptrcheck_abi_assume_single()

/* The function cannot be used under bounds checking; R is its replacement. */
#define _LIBC_PTRCHECK_REPLACED(R) __ptrcheck_unavailable_r(R)

/* Give pointer P bounds of S bytes, on the caller's word. Without bounds
 * checking there is nothing to give, and P stands as it is. */
#if __has_feature(bounds_safety)
#define _LIBC_FORGE_PTR(P, S) __unsafe_forge_bidi_indexable(__typeof__(*(P)) *, P, S)
#else
#define _LIBC_FORGE_PTR(P, S) (P)
#endif

#endif
