/* Corrections to <sys/cdefs.h> for C before C99 and for bounds
 * checking: the generated header records the macros of today's plain C. */
#ifndef _SYSROOT_INLINES_SYS_CDEFS_H_
#define _SYSROOT_INLINES_SYS_CDEFS_H_

/* Without the C99 keyword, the compiler's own __restrict serves as it is. */
#if !defined(__cplusplus) && (!defined(__STDC_VERSION__) || __STDC_VERSION__ < 199901L)
#undef __restrict
#endif

/* Likewise for inline, which strict C89 lacks. */
#if !defined(__cplusplus) && defined(__STRICT_ANSI__) \
    && (!defined(__STDC_VERSION__) || __STDC_VERSION__ < 199901L)
#undef __header_inline
#define __header_inline __inline__
#endif

/* Pointers with their bounds beside them, under clang's -fbounds-safety. */
#if __has_feature(bounds_safety)
#undef __header_indexable
#undef __header_bidi_indexable
#define __header_indexable __indexable
#define __header_bidi_indexable __bidi_indexable
#endif

#endif
