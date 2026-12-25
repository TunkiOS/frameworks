/* Function-like macros of <secure/_strings.h>: bcopy and bzero, checked as
 * the memmove and memset they amount to. */
#ifndef _SYSROOT_INLINES_SECURE__STRINGS_H_
#define _SYSROOT_INLINES_SECURE__STRINGS_H_

#if _USE_FORTIFY_LEVEL > 0

#define __bcopy_chk_func(src, dst, ...) \
    ((void)__builtin___memmove_chk(dst, src, __VA_ARGS__, __darwin_obsz0(dst)))
#define __bzero_chk_func(dst, ...) \
    ((void)__builtin___memset_chk(dst, 0, __VA_ARGS__, __darwin_obsz0(dst)))

#if !defined(_POSIX_C_SOURCE) || defined(_DARWIN_C_SOURCE)
#define bcopy(...) __bcopy_chk_func(__VA_ARGS__)
#define bzero(...) __bzero_chk_func(__VA_ARGS__)
#endif

#endif

#endif
