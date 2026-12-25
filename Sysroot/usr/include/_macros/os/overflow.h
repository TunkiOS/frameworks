/* Arithmetic that reports overflow, for <os/overflow.h>, over the compiler's builtins. */
#ifndef _SYSROOT_MACROS_OS_OVERFLOW_H_
#define _SYSROOT_MACROS_OS_OVERFLOW_H_

/* Each stores the wrapped result in *res and is true if it overflowed. */
#define os_add_overflow(a, b, res) __os_warn_unused(__builtin_add_overflow((a), (b), (res)))
#define os_sub_overflow(a, b, res) __os_warn_unused(__builtin_sub_overflow((a), (b), (res)))
#define os_mul_overflow(a, b, res) __os_warn_unused(__builtin_mul_overflow((a), (b), (res)))

/* Two operations, true if either overflowed. */
#define __sysroot_overflow2(first, a, b, second, c, res) __extension__({ \
    __typeof__(*(res)) __sysroot_partial; \
    bool __sysroot_first = __builtin_##first##_overflow((a), (b), &__sysroot_partial); \
    bool __sysroot_second = __builtin_##second##_overflow(__sysroot_partial, (c), (res)); \
    __os_warn_unused(__sysroot_first | __sysroot_second); \
})
#define os_add3_overflow(a, b, c, res) __sysroot_overflow2(add, a, b, add, c, res)
#define os_sub3_overflow(a, b, c, res) __sysroot_overflow2(sub, a, b, sub, c, res)
#define os_mul3_overflow(a, b, c, res) __sysroot_overflow2(mul, a, b, mul, c, res)

/* (a + b) * x, and a * x + b. */
#define os_add_and_mul_overflow(a, b, x, res) __sysroot_overflow2(add, a, b, mul, x, res)
#define os_mul_and_add_overflow(a, x, b, res) __sysroot_overflow2(mul, a, x, add, b, res)

/* Conversion to *res's type, and adding or taking one in place. */
#define os_convert_overflow(a, res) os_add_overflow((a), 0, (res))
#define os_inc_overflow(res) os_add_overflow(*(res), 1, (res))
#define os_dec_overflow(res) os_sub_overflow(*(res), 1, (res))

#endif
