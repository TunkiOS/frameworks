/* The function <os/overflow.h> passes its results through. */
#ifndef _SYSROOT_INLINES_OS_OVERFLOW_H_
#define _SYSROOT_INLINES_OS_OVERFLOW_H_

/* Its result is one the compiler warns about when it is ignored. */
static inline bool __attribute__((__always_inline__)) __attribute__((__warn_unused_result__))
__os_warn_unused(const bool x) {
    return x;
}

#endif
