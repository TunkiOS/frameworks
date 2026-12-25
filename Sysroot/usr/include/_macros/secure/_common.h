/* Function-like macros of <secure/_common.h>: how many bytes the compiler
 * knows an object to have. */
#ifndef _SYSROOT_MACROS_SECURE__COMMON_H_
#define _SYSROOT_MACROS_SECURE__COMMON_H_

/* To the end of the whole object, for functions that copy bytes. */
#define __darwin_obsz0(object) __builtin_object_size(object, 0)
/* The same, or from level 2 only to the end of the member pointed to, for
 * functions that write strings. */
#define __darwin_obsz(object) __builtin_object_size(object, _USE_FORTIFY_LEVEL > 1 ? 1 : 0)

#endif
