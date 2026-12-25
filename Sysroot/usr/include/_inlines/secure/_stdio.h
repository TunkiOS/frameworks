/* Function-like macros of <secure/_stdio.h>: the functions that print to
 * memory, by the compiler's checking builtins. */
#ifndef _SYSROOT_INLINES_SECURE__STDIO_H_
#define _SYSROOT_INLINES_SECURE__STDIO_H_

#if _USE_FORTIFY_LEVEL > 0

/* flag asks the library for more checks of the format; 0 for none. */
#define __sprintf_chk_func(str, flag, ...) \
    __builtin___sprintf_chk(str, flag, __darwin_obsz(str), __VA_ARGS__)
#define __vsprintf_chk_func(str, flag, format, ap) \
    __builtin___vsprintf_chk(str, flag, __darwin_obsz(str), format, ap)
#define __snprintf_chk_func(str, len, flag, ...) \
    __builtin___snprintf_chk(str, len, flag, __darwin_obsz(str), __VA_ARGS__)
#define __vsnprintf_chk_func(str, len, flag, format, ap) \
    __builtin___vsnprintf_chk(str, len, flag, __darwin_obsz(str), format, ap)

#define sprintf(str, ...) __sprintf_chk_func(str, 0, __VA_ARGS__)
#define vsprintf(str, ...) __vsprintf_chk_func(str, 0, __VA_ARGS__)
#define snprintf(str, len, ...) __snprintf_chk_func(str, len, 0, __VA_ARGS__)
#define vsnprintf(str, len, ...) __vsnprintf_chk_func(str, len, 0, __VA_ARGS__)

#endif

#endif
