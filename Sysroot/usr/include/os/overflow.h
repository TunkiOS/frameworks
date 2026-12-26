/*
 * Integer arithmetic that says when the exact result does not fit: each
 * stores what fits and is true if something was lost. They are clang's
 * checked arithmetic builtins, and warn if the answer is not used.
 */
#ifndef _SYSROOT_OS_OVERFLOW_H
#define _SYSROOT_OS_OVERFLOW_H

#include <os/base.h>
#include <stdbool.h>

OS_ALWAYS_INLINE OS_WARN_RESULT
static __inline__ bool _sysroot_overflowed(bool lost) {
    return lost;
}

/* a + b, a - b and a * b, for any mix of integer types. */
#define os_add_overflow(a, b, result) _sysroot_overflowed(__builtin_add_overflow((a), (b), (result)))
#define os_sub_overflow(a, b, result) _sysroot_overflowed(__builtin_sub_overflow((a), (b), (result)))
#define os_mul_overflow(a, b, result) _sysroot_overflowed(__builtin_mul_overflow((a), (b), (result)))

/* One more or one less, in place. */
#define _SYSROOT_OS_STEP(operation, place) \
    _sysroot_overflowed(__extension__({ \
        __typeof__(place) _sysroot_place = (place); \
        operation(*_sysroot_place, 1, _sysroot_place); \
    }))
#define os_inc_overflow(place) _SYSROOT_OS_STEP(__builtin_add_overflow, place)
#define os_dec_overflow(place) _SYSROOT_OS_STEP(__builtin_sub_overflow, place)

/* Two steps: a + b + c, a * b + c and (a + b) * c. The first step's result
 * has the final one's type, and losing something in either counts, even if
 * the exact answer would fit. */
#define _SYSROOT_OS_STEPS(first, a, b, second, c, result) \
    _sysroot_overflowed(__extension__({ \
        __typeof__(*(result)) _sysroot_step; \
        const bool _sysroot_lost = first((a), (b), &_sysroot_step); \
        second(_sysroot_step, (c), (result)) | _sysroot_lost; \
    }))
#define os_add3_overflow(a, b, c, result) \
    _SYSROOT_OS_STEPS(__builtin_add_overflow, a, b, __builtin_add_overflow, c, result)
#define os_mul_and_add_overflow(a, b, c, result) \
    _SYSROOT_OS_STEPS(__builtin_mul_overflow, a, b, __builtin_add_overflow, c, result)
#define os_add_and_mul_overflow(a, b, c, result) \
    _SYSROOT_OS_STEPS(__builtin_add_overflow, a, b, __builtin_mul_overflow, c, result)

/* A value in another type. */
#define os_convert_overflow(value, result) os_add_overflow((value), 0, (result))

#endif
