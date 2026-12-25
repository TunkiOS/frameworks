/* Function-like macros of <pthread.h>: cleanup handlers, the list of JIT
 * writers, and annotations for Swift. */
#ifndef _SYSROOT_MACROS_PTHREAD_H_
#define _SYSROOT_MACROS_PTHREAD_H_

/* Run func(val) if the thread ends before the matching pop. Push opens a
 * block that pop closes, as POSIX allows; the record lives in that block and
 * heads the thread's list of handlers. */
#define pthread_cleanup_push(func, val) \
    { \
        const pthread_t __sysroot_self = pthread_self(); \
        struct __darwin_pthread_handler_rec __sysroot_handler = \
            { func, val, __sysroot_self->__cleanup_stack }; \
        __sysroot_self->__cleanup_stack = &__sysroot_handler;

/* Take the handler off the list, and call it when execute is nonzero. */
#define pthread_cleanup_pop(execute) \
        __sysroot_self->__cleanup_stack = __sysroot_handler.__next; \
        if (execute) \
            __sysroot_handler.__routine(__sysroot_handler.__arg); \
    }

/* The functions this image lets pthread_jit_write_with_callback_np() call.
 * The runtime looks for the list, which a null pointer ends, in a section of
 * its own (seen in an object file built with the macro on macOS 27). */
#define PTHREAD_JIT_WRITE_ALLOW_CALLBACKS_NP(...) \
    __attribute__((__used__, __section__("__DATA_CONST,__pth_jit_func"))) \
    static const pthread_jit_write_callback_t __pthread_jit_write_callback_allowlist[] = \
        { __VA_ARGS__, 0 }

/* Keep a function out of Swift's async code. */
#define __PTHREAD_SWIFT_UNAVAILABLE_FROM_ASYNC(msg) __swift_unavailable_from_async(msg)

#endif
