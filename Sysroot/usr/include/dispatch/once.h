/* Something done once in the life of a program. See dispatch_once(3). */
#ifndef _SYSROOT_DISPATCH_ONCE_H
#define _SYSROOT_DISPATCH_ONCE_H

#include <dispatch/object.h>
#include <stdint.h>

OS_ASSUME_NONNULL_BEGIN

/* 0 at first, and a variable that lives as long as the program. */
_SYSROOT_DISPATCH_HIDDEN("use a global or a static variable, which is made once")
typedef intptr_t dispatch_once_t;

/* The first call for a variable does the work, and the others wait for it. */
OS_EXPORT void dispatch_once_f(dispatch_once_t *once, void *_Nullable context, dispatch_function_t function)
    OS_NOTHROW _SYSROOT_DISPATCH_HIDDEN("use a global or a static variable, which is made once");
#ifdef __BLOCKS__
OS_EXPORT void dispatch_once(dispatch_once_t *once, OS_NOESCAPE dispatch_block_t block)
    OS_NOTHROW _SYSROOT_DISPATCH_HIDDEN("use a global or a static variable, which is made once");
#endif

OS_ASSUME_NONNULL_END

#endif
