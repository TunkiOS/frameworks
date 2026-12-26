/*
 * Functions of vectors element by element, and of all of a vector's
 * elements together.
 */
#ifndef _SYSROOT_SIMD_COMMON_H
#define _SYSROOT_SIMD_COMMON_H

#include <simd/logic.h>
#include <simd/vector_types.h>

/* The absolute value. The lowest integer, which has none, is itself. */
#define _SYSROOT_SIMD_ABS(name, element, count, ...)          \
    _SYSROOT_SIMD_VALUE name##count simd_abs(name##count x) { \
        return __builtin_elementwise_abs(x);                  \
    }
_SYSROOT_SIMD_SIGNED(_SYSROOT_SIMD_ABS)
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_ABS)

/* The lesser, the greater, and x kept between two limits. Of a number and a
 * NaN, min and max give the number; of two zeros, either. */
#define _SYSROOT_SIMD_LIMITS(name, element, count, ...)                                                  \
    _SYSROOT_SIMD_VALUE name##count simd_min(name##count x, name##count y) {                             \
        return __builtin_elementwise_min(x, y);                                                          \
    }                                                                                                    \
    _SYSROOT_SIMD_VALUE name##count simd_max(name##count x, name##count y) {                             \
        return __builtin_elementwise_max(x, y);                                                          \
    }                                                                                                    \
    _SYSROOT_SIMD_VALUE name##count simd_clamp(name##count x, name##count lowest, name##count highest) { \
        return simd_min(simd_max(x, lowest), highest);                                                   \
    }
_SYSROOT_SIMD_INTEGERS(_SYSROOT_SIMD_LIMITS)
_SYSROOT_SIMD_LIMITS(float, float, )
_SYSROOT_SIMD_LIMITS(double, double, )
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_LIMITS)

/* Whether every element of one equals the other's. */
#define _SYSROOT_SIMD_EQUAL(name, element, count, ...)                       \
    _SYSROOT_SIMD_VALUE simd_bool simd_equal(name##count x, name##count y) { \
        return simd_all(x == y);                                             \
    }
_SYSROOT_SIMD_INTEGERS(_SYSROOT_SIMD_EQUAL)
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_EQUAL)

/* The sum, least and greatest of the elements. The sum of integers is of
 * their own type, and wraps. */
#define _SYSROOT_SIMD_REDUCE_INTEGERS(name, element, count, ...) \
    _SYSROOT_SIMD_VALUE element simd_reduce_add(name##count x) { \
        return __builtin_reduce_add(x);                          \
    }                                                            \
    _SYSROOT_SIMD_VALUE element simd_reduce_min(name##count x) { \
        return __builtin_reduce_min(x);                          \
    }                                                            \
    _SYSROOT_SIMD_VALUE element simd_reduce_max(name##count x) { \
        return __builtin_reduce_max(x);                          \
    }
_SYSROOT_SIMD_INTEGERS(_SYSROOT_SIMD_REDUCE_INTEGERS)

/* Reals are added in an order that is part of the result: a vector's lower
 * half and upper half first, down to two elements. */
#define _SYSROOT_SIMD_REDUCE_REALS(name, element)                                                   \
    _SYSROOT_SIMD_VALUE element simd_reduce_add(name##2 x) { return x.x + x.y; }                    \
    _SYSROOT_SIMD_VALUE element simd_reduce_add(name##3 x) { return x.x + x.y + x.z; }              \
    _SYSROOT_SIMD_VALUE element simd_reduce_add(name##4 x) { return simd_reduce_add(x.lo + x.hi); } \
    _SYSROOT_SIMD_VALUE element simd_reduce_add(name##8 x) { return simd_reduce_add(x.lo + x.hi); }
_SYSROOT_SIMD_REDUCE_REALS(simd_float, float)
_SYSROOT_SIMD_VALUE float simd_reduce_add(simd_float16 x) { return simd_reduce_add(x.lo + x.hi); }
_SYSROOT_SIMD_REDUCE_REALS(simd_double, double)
/* The least and greatest leave NaNs out, unless there is nothing else.
 * macOS's give the NaN on arm64, but for some counts of elements only. */
#define _SYSROOT_SIMD_EXTREMES(name, element, count, ...)        \
    _SYSROOT_SIMD_VALUE element simd_reduce_min(name##count x) { \
        return __builtin_reduce_min(x);                          \
    }                                                            \
    _SYSROOT_SIMD_VALUE element simd_reduce_max(name##count x) { \
        return __builtin_reduce_max(x);                          \
    }
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_EXTREMES)

/* 1, -1, or 0 for a zero and for a NaN. */
_SYSROOT_SIMD_VALUE float simd_sign(float x) { return (float)((x > 0) - (x < 0)); }
_SYSROOT_SIMD_VALUE double simd_sign(double x) { return (double)((x > 0) - (x < 0)); }
/* 0 where x is below the edge and 1 where it is not. */
_SYSROOT_SIMD_VALUE float simd_step(float edge, float x) { return x < edge ? 0 : 1; }
_SYSROOT_SIMD_VALUE double simd_step(double edge, double x) { return x < edge ? 0 : 1; }
#define _SYSROOT_SIMD_STEPS(name, element, count, maskName)                         \
    _SYSROOT_SIMD_VALUE name##count simd_sign(name##count x) {                      \
        const name##count zero = 0, one = 1;                                        \
        return simd_bitselect(simd_bitselect(zero, one, x > zero), -one, x < zero); \
    }                                                                               \
    _SYSROOT_SIMD_VALUE name##count simd_step(name##count edge, name##count x) {    \
        const name##count zero = 0, one = 1;                                        \
        return simd_bitselect(one, zero, x < edge);                                 \
    }
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_STEPS)

/*
 * mix      from x at 0 to y at 1, along a line
 * recip    1 / x
 * rsqrt    1 / sqrt(x)
 * fract    x less the integer below it: always less than 1
 * smoothstep  0 up to the first edge, 1 from the second, and between them
 *             the cubic that is level at both
 * The precise and fast forms of recip and rsqrt are the same here; macOS's
 * fast ones are off by as much as a few hundred units in the last place, and
 * its others, of floats, by one or two.
 */
#define _SYSROOT_SIMD_COMMON(name, element, count, ...)                                                \
    _SYSROOT_SIMD_VALUE name##count simd_mix(name##count x, name##count y, name##count t) {            \
        return x + t * (y - x);                                                                        \
    }                                                                                                  \
    _SYSROOT_SIMD_VALUE name##count simd_precise_recip(name##count x) { return 1 / x; }                \
    _SYSROOT_SIMD_VALUE name##count simd_fast_recip(name##count x) { return 1 / x; }                   \
    _SYSROOT_SIMD_VALUE name##count simd_recip(name##count x) { return 1 / x; }                        \
    _SYSROOT_SIMD_VALUE name##count simd_precise_rsqrt(name##count x) {                                \
        return 1 / __builtin_elementwise_sqrt(x);                                                      \
    }                                                                                                  \
    _SYSROOT_SIMD_VALUE name##count simd_fast_rsqrt(name##count x) { return simd_precise_rsqrt(x); }   \
    _SYSROOT_SIMD_VALUE name##count simd_rsqrt(name##count x) { return simd_precise_rsqrt(x); }        \
    _SYSROOT_SIMD_VALUE name##count simd_fract(name##count x) {                                        \
        const name##count belowOne =                                                                   \
            (element)(sizeof(element) == 4 ? 1 - __FLT_EPSILON__ / 2 : 1 - __DBL_EPSILON__ / 2);       \
        return simd_min(x - __builtin_elementwise_floor(x), belowOne);                                 \
    }                                                                                                  \
    _SYSROOT_SIMD_VALUE name##count simd_smoothstep(name##count from, name##count to, name##count x) { \
        const name##count zero = 0, one = 1, t = simd_clamp((x - from) / (to - from), zero, one);      \
        return t * t * (3 - 2 * t);                                                                    \
    }
_SYSROOT_SIMD_COMMON(float, float, )
_SYSROOT_SIMD_COMMON(double, double, )
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_COMMON)

/* Another name for mix, and the names all of these had before. */
#define simd_lerp simd_mix
#define vector_abs simd_abs
#define vector_clamp simd_clamp
#define vector_fast_recip simd_fast_recip
#define vector_fast_rsqrt simd_fast_rsqrt
#define vector_fract simd_fract
#define vector_max simd_max
#define vector_min simd_min
#define vector_mix simd_mix
#define vector_precise_recip simd_precise_recip
#define vector_precise_rsqrt simd_precise_rsqrt
#define vector_recip simd_recip
#define vector_reduce_add simd_reduce_add
#define vector_reduce_max simd_reduce_max
#define vector_reduce_min simd_reduce_min
#define vector_rsqrt simd_rsqrt
#define vector_sign simd_sign
#define vector_smoothstep simd_smoothstep
#define vector_step simd_step

#endif
