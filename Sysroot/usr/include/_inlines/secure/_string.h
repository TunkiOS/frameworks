/* Function-like macros of <secure/_string.h>: the functions of <string.h>
 * that write to memory, by the compiler's checking builtins, which stop the
 * program rather than write past the object. They are here because the
 * header removes any earlier macros of the names. */
#ifndef _SYSROOT_INLINES_SECURE__STRING_H_
#define _SYSROOT_INLINES_SECURE__STRING_H_

#if _USE_FORTIFY_LEVEL > 0

/* Bytes: any part of the object. */
#define __memcpy_chk_func(dest, ...) \
    __builtin___memcpy_chk(dest, __VA_ARGS__, __darwin_obsz0(dest))
#define __memmove_chk_func(dest, ...) \
    __builtin___memmove_chk(dest, __VA_ARGS__, __darwin_obsz0(dest))
#define __memset_chk_func(dest, ...) \
    __builtin___memset_chk(dest, __VA_ARGS__, __darwin_obsz0(dest))
#define __memccpy_chk_func(dest, ...) \
    __builtin___memccpy_chk(dest, __VA_ARGS__, __darwin_obsz0(dest))

/* Strings. */
#define __strcpy_chk_func(dest, ...) \
    __builtin___strcpy_chk(dest, __VA_ARGS__, __darwin_obsz(dest))
#define __strcat_chk_func(dest, ...) \
    __builtin___strcat_chk(dest, __VA_ARGS__, __darwin_obsz(dest))
#define __strncpy_chk_func(dest, ...) \
    __builtin___strncpy_chk(dest, __VA_ARGS__, __darwin_obsz(dest))
#define __strncat_chk_func(dest, ...) \
    __builtin___strncat_chk(dest, __VA_ARGS__, __darwin_obsz(dest))
#define __stpcpy_chk_func(dest, ...) \
    __builtin___stpcpy_chk(dest, __VA_ARGS__, __darwin_obsz(dest))
#define __stpncpy_chk_func(dest, ...) \
    __builtin___stpncpy_chk(dest, __VA_ARGS__, __darwin_obsz(dest))
#define __strlcpy_chk_func(dest, ...) \
    __builtin___strlcpy_chk(dest, __VA_ARGS__, __darwin_obsz(dest))
#define __strlcat_chk_func(dest, ...) \
    __builtin___strlcat_chk(dest, __VA_ARGS__, __darwin_obsz(dest))

#define memcpy(...) __memcpy_chk_func(__VA_ARGS__)
#define memmove(...) __memmove_chk_func(__VA_ARGS__)
#define memset(...) __memset_chk_func(__VA_ARGS__)
#define memccpy(...) __memccpy_chk_func(__VA_ARGS__)
#define strcpy(...) __strcpy_chk_func(__VA_ARGS__)
#define strcat(...) __strcat_chk_func(__VA_ARGS__)
#define strncpy(...) __strncpy_chk_func(__VA_ARGS__)
#define strncat(...) __strncat_chk_func(__VA_ARGS__)
#define stpcpy(...) __stpcpy_chk_func(__VA_ARGS__)
#define stpncpy(...) __stpncpy_chk_func(__VA_ARGS__)

#if !defined(_POSIX_C_SOURCE) || defined(_DARWIN_C_SOURCE)
#define strlcpy(...) __strlcpy_chk_func(__VA_ARGS__)
#define strlcat(...) __strlcat_chk_func(__VA_ARGS__)
#endif

#endif

#endif
