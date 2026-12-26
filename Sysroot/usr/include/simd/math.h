/*
 * The C library's math functions on vectors, element by element. With these,
 * <tgmath.h>'s sin(x) takes a vector: its macros call __tg_sin, which is
 * defined here for the vector types, for the type __tg_promote gives.
 *
 * What the system's library has for a vector of 16 bytes is called for it.
 * Shorter vectors are filled up with their own elements, and longer ones are
 * done in halves.
 */
#ifndef _SYSROOT_SIMD_MATH_H
#define _SYSROOT_SIMD_MATH_H

#include <math.h>
#include <simd/common.h>
#include <simd/vector_types.h>
#ifndef __cplusplus
#include <tgmath.h>

/* The type to compute in. It is only named, never called. */
#define _SYSROOT_SIMD_PROMOTE(name, element, count, ...) \
    static name##count __attribute__((__overloadable__)) __tg_promote(name##count);
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_PROMOTE)
#endif

/* The library's functions of one vector and of two. */
#define _SYSROOT_SIMD_MATH_1(name)                                                                       \
    __BEGIN_DECLS                                                                                        \
    simd_float4 _simd_##name##_f4(simd_float4 x);                                                        \
    simd_double2 _simd_##name##_d2(simd_double2 x);                                                      \
    __END_DECLS                                                                                          \
    _SYSROOT_SIMD_VALUE simd_float2 __tg_##name(simd_float2 x) { return _simd_##name##_f4(x.xyxy).lo; }  \
    _SYSROOT_SIMD_VALUE simd_float3 __tg_##name(simd_float3 x) { return _simd_##name##_f4(x.xyzz).xyz; } \
    _SYSROOT_SIMD_VALUE simd_float4 __tg_##name(simd_float4 x) { return _simd_##name##_f4(x); }          \
    _SYSROOT_SIMD_IN_HALVES_1(name, simd_float8)                                                         \
    _SYSROOT_SIMD_IN_HALVES_1(name, simd_float16)                                                        \
    _SYSROOT_SIMD_VALUE simd_double2 __tg_##name(simd_double2 x) { return _simd_##name##_d2(x); }        \
    _SYSROOT_SIMD_IN_HALVES_1(name, simd_double4)                                                        \
    _SYSROOT_SIMD_VALUE simd_double3 __tg_##name(simd_double3 x) { return __tg_##name(x.xyzz).xyz; }     \
    _SYSROOT_SIMD_IN_HALVES_1(name, simd_double8)
#define _SYSROOT_SIMD_IN_HALVES_1(name, type)      \
    _SYSROOT_SIMD_VALUE type __tg_##name(type x) { \
        type result;                               \
        result.lo = __tg_##name(x.lo);             \
        result.hi = __tg_##name(x.hi);             \
        return result;                             \
    }
#define _SYSROOT_SIMD_MATH_2(name)                                                 \
    __BEGIN_DECLS                                                                  \
    simd_float4 _simd_##name##_f4(simd_float4 x, simd_float4 y);                   \
    simd_double2 _simd_##name##_d2(simd_double2 x, simd_double2 y);                \
    __END_DECLS                                                                    \
    _SYSROOT_SIMD_VALUE simd_float2 __tg_##name(simd_float2 x, simd_float2 y) {    \
        return _simd_##name##_f4(x.xyxy, y.xyxy).lo;                               \
    }                                                                              \
    _SYSROOT_SIMD_VALUE simd_float3 __tg_##name(simd_float3 x, simd_float3 y) {    \
        return _simd_##name##_f4(x.xyzz, y.xyzz).xyz;                              \
    }                                                                              \
    _SYSROOT_SIMD_VALUE simd_float4 __tg_##name(simd_float4 x, simd_float4 y) {    \
        return _simd_##name##_f4(x, y);                                            \
    }                                                                              \
    _SYSROOT_SIMD_IN_HALVES_2(name, simd_float8)                                   \
    _SYSROOT_SIMD_IN_HALVES_2(name, simd_float16)                                  \
    _SYSROOT_SIMD_VALUE simd_double2 __tg_##name(simd_double2 x, simd_double2 y) { \
        return _simd_##name##_d2(x, y);                                            \
    }                                                                              \
    _SYSROOT_SIMD_IN_HALVES_2(name, simd_double4)                                  \
    _SYSROOT_SIMD_VALUE simd_double3 __tg_##name(simd_double3 x, simd_double3 y) { \
        return __tg_##name(x.xyzz, y.xyzz).xyz;                                    \
    }                                                                              \
    _SYSROOT_SIMD_IN_HALVES_2(name, simd_double8)
#define _SYSROOT_SIMD_IN_HALVES_2(name, type)              \
    _SYSROOT_SIMD_VALUE type __tg_##name(type x, type y) { \
        type result;                                       \
        result.lo = __tg_##name(x.lo, y.lo);               \
        result.hi = __tg_##name(x.hi, y.hi);               \
        return result;                                     \
    }

/* Trigonometric and hyperbolic. Those named with pi take x times pi. */
_SYSROOT_SIMD_MATH_1(sin)
_SYSROOT_SIMD_MATH_1(cos)
_SYSROOT_SIMD_MATH_1(tan)
_SYSROOT_SIMD_MATH_1(sinpi)
_SYSROOT_SIMD_MATH_1(cospi)
_SYSROOT_SIMD_MATH_1(tanpi)
_SYSROOT_SIMD_MATH_1(asin)
_SYSROOT_SIMD_MATH_1(acos)
_SYSROOT_SIMD_MATH_1(atan)
_SYSROOT_SIMD_MATH_2(atan2)
_SYSROOT_SIMD_MATH_1(sinh)
_SYSROOT_SIMD_MATH_1(cosh)
_SYSROOT_SIMD_MATH_1(tanh)
_SYSROOT_SIMD_MATH_1(asinh)
_SYSROOT_SIMD_MATH_1(acosh)
_SYSROOT_SIMD_MATH_1(atanh)

/* Exponentials, logarithms, powers and roots. */
_SYSROOT_SIMD_MATH_1(exp)
_SYSROOT_SIMD_MATH_1(exp2)
_SYSROOT_SIMD_MATH_1(exp10)
_SYSROOT_SIMD_MATH_1(expm1)
_SYSROOT_SIMD_MATH_1(log)
_SYSROOT_SIMD_MATH_1(log2)
_SYSROOT_SIMD_MATH_1(log10)
_SYSROOT_SIMD_MATH_1(log1p)
_SYSROOT_SIMD_MATH_2(pow)
_SYSROOT_SIMD_MATH_2(hypot)
_SYSROOT_SIMD_MATH_1(cbrt)

/* Error and gamma functions. */
_SYSROOT_SIMD_MATH_1(erf)
_SYSROOT_SIMD_MATH_1(erfc)
_SYSROOT_SIMD_MATH_1(tgamma)
_SYSROOT_SIMD_MATH_1(lgamma)

/* Remainders, and the next value from x toward y. */
_SYSROOT_SIMD_MATH_2(fmod)
_SYSROOT_SIMD_MATH_2(remainder)
_SYSROOT_SIMD_MATH_2(nextafter)

/* A sine and a cosine at once, each written where it is told. */
#define _SYSROOT_SIMD_SINCOS(name)                                                                   \
    __BEGIN_DECLS                                                                                    \
    void _simd_##name##_f4(simd_float4 x, simd_float4 *sine, simd_float4 *cosine);                   \
    void _simd_##name##_d2(simd_double2 x, simd_double2 *sine, simd_double2 *cosine);                \
    __END_DECLS                                                                                      \
    _SYSROOT_SIMD_PLACE void __tg_##name(simd_float4 x, simd_float4 *sine, simd_float4 *cosine) {    \
        _simd_##name##_f4(x, sine, cosine);                                                          \
    }                                                                                                \
    _SYSROOT_SIMD_SINCOS_PART(name, simd_float2, simd_float4, xyxy, xy)                              \
    _SYSROOT_SIMD_SINCOS_PART(name, simd_float3, simd_float4, xyzz, xyz)                             \
    _SYSROOT_SIMD_SINCOS_HALVES(name, simd_float8, simd_float4)                                      \
    _SYSROOT_SIMD_SINCOS_HALVES(name, simd_float16, simd_float8)                                     \
    _SYSROOT_SIMD_PLACE void __tg_##name(simd_double2 x, simd_double2 *sine, simd_double2 *cosine) { \
        _simd_##name##_d2(x, sine, cosine);                                                          \
    }                                                                                                \
    _SYSROOT_SIMD_SINCOS_HALVES(name, simd_double4, simd_double2)                                    \
    _SYSROOT_SIMD_SINCOS_PART(name, simd_double3, simd_double4, xyzz, xyz)                           \
    _SYSROOT_SIMD_SINCOS_HALVES(name, simd_double8, simd_double4)
#define _SYSROOT_SIMD_SINCOS_PART(name, type, whole, filled, part)           \
    _SYSROOT_SIMD_PLACE void __tg_##name(type x, type *sine, type *cosine) { \
        whole sines, cosines;                                                \
        __tg_##name(x.filled, &sines, &cosines);                             \
        *sine = sines.part;                                                  \
        *cosine = cosines.part;                                              \
    }
#define _SYSROOT_SIMD_SINCOS_HALVES(name, type, half)                        \
    _SYSROOT_SIMD_PLACE void __tg_##name(type x, type *sine, type *cosine) { \
        half sines[2], cosines[2];                                           \
        __tg_##name(x.lo, &sines[0], &cosines[0]);                           \
        __tg_##name(x.hi, &sines[1], &cosines[1]);                           \
        sine->lo = sines[0];                                                 \
        sine->hi = sines[1];                                                 \
        cosine->lo = cosines[0];                                             \
        cosine->hi = cosines[1];                                             \
    }
_SYSROOT_SIMD_SINCOS(sincos)
_SYSROOT_SIMD_SINCOS(sincospi)

/*
 * What the compiler has for vectors: roots, rounding (rint by the current
 * mode, round with halves away from zero), signs, limits that take the
 * number of a number and a NaN, x * y + z rounded once, and the amount by
 * which x is above y. simd_muladd is x * y + z rounded as is quickest.
 *
 * QUIRK: fdim of an infinity and itself is a NaN, where C's is 0. Observed on
 * macOS 27.0 by calling it for vectors of float and double.
 */
#define _SYSROOT_SIMD_COMPILED(name, element, count, ...)                                                \
    _SYSROOT_SIMD_VALUE name##count __tg_sqrt(name##count x) { return __builtin_elementwise_sqrt(x); }   \
    _SYSROOT_SIMD_VALUE name##count __tg_ceil(name##count x) { return __builtin_elementwise_ceil(x); }   \
    _SYSROOT_SIMD_VALUE name##count __tg_floor(name##count x) { return __builtin_elementwise_floor(x); } \
    _SYSROOT_SIMD_VALUE name##count __tg_trunc(name##count x) { return __builtin_elementwise_trunc(x); } \
    _SYSROOT_SIMD_VALUE name##count __tg_rint(name##count x) { return __builtin_elementwise_rint(x); }   \
    _SYSROOT_SIMD_VALUE name##count __tg_round(name##count x) { return __builtin_elementwise_round(x); } \
    _SYSROOT_SIMD_VALUE name##count __tg_fabs(name##count x) { return __builtin_elementwise_abs(x); }    \
    _SYSROOT_SIMD_VALUE name##count __tg_copysign(name##count x, name##count y) {                        \
        return __builtin_elementwise_copysign(x, y);                                                     \
    }                                                                                                    \
    _SYSROOT_SIMD_VALUE name##count __tg_fmin(name##count x, name##count y) { return simd_min(x, y); }   \
    _SYSROOT_SIMD_VALUE name##count __tg_fmax(name##count x, name##count y) { return simd_max(x, y); }   \
    _SYSROOT_SIMD_VALUE name##count __tg_fma(name##count x, name##count y, name##count z) {              \
        return __builtin_elementwise_fma(x, y, z);                                                       \
    }                                                                                                    \
    _SYSROOT_SIMD_VALUE name##count __tg_fdim(name##count x, name##count y) {                            \
        const name##count zero = 0;                                                                      \
        return simd_bitselect(x - y, zero, x < y);                                                       \
    }                                                                                                    \
    _SYSROOT_SIMD_MULADD(name##count)
#define _SYSROOT_SIMD_MULADD(type) \
    _SYSROOT_SIMD_VALUE type simd_muladd(type x, type y, type z) { return x * y + z; }
_SYSROOT_SIMD_MULADD(float)
_SYSROOT_SIMD_MULADD(double)
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_COMPILED)

/* Classification: what a comparison gives, for each element. */
#define _SYSROOT_SIMD_CLASSIFY(name, element, count, maskName)                                                  \
    _SYSROOT_SIMD_VALUE maskName##count __tg_isnan(name##count x) { return x != x; }                            \
    _SYSROOT_SIMD_VALUE maskName##count __tg_isinf(name##count x) {                                             \
        return simd_abs(x) == (element)__builtin_inf();                                                         \
    }                                                                                                           \
    _SYSROOT_SIMD_VALUE maskName##count __tg_isfinite(name##count x) {                                          \
        return simd_abs(x) < (element)__builtin_inf();                                                          \
    }                                                                                                           \
    _SYSROOT_SIMD_VALUE maskName##count __tg_isnormal(name##count x) {                                          \
        return __tg_isfinite(x) & (simd_abs(x) >= (element)(sizeof(element) == 4 ? __FLT_MIN__ : __DBL_MIN__)); \
    }
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_CLASSIFY)

#ifndef __cplusplus
/* The same for one number, so that one macro serves both. */
#define _SYSROOT_SIMD_CLASSIFY_ONE(element)                                            \
    _SYSROOT_SIMD_VALUE int __tg_isnan(element x) { return __builtin_isnan(x); }       \
    _SYSROOT_SIMD_VALUE int __tg_isinf(element x) { return __builtin_isinf(x); }       \
    _SYSROOT_SIMD_VALUE int __tg_isfinite(element x) { return __builtin_isfinite(x); } \
    _SYSROOT_SIMD_VALUE int __tg_isnormal(element x) { return __builtin_isnormal(x); }
_SYSROOT_SIMD_CLASSIFY_ONE(float)
_SYSROOT_SIMD_CLASSIFY_ONE(double)
_SYSROOT_SIMD_CLASSIFY_ONE(long double)

/* The functions of one number that <math.h> has only by these names, being
 * no part of standard C. */
#define _SYSROOT_SIMD_BEYOND_C(name)                                          \
    float __##name##f(float x);                                               \
    double __##name(double x);                                                \
    _SYSROOT_SIMD_VALUE float __tg_##name(float x) { return __##name##f(x); } \
    _SYSROOT_SIMD_VALUE double __tg_##name(double x) { return __##name(x); }
_SYSROOT_SIMD_BEYOND_C(sinpi)
_SYSROOT_SIMD_BEYOND_C(cospi)
_SYSROOT_SIMD_BEYOND_C(tanpi)
_SYSROOT_SIMD_BEYOND_C(exp10)
#define _SYSROOT_SIMD_SINCOS_ONE(name)                                                                          \
    _SYSROOT_SIMD_PLACE void __tg_##name(float x, float *sine, float *cosine) { __##name##f(x, sine, cosine); } \
    _SYSROOT_SIMD_PLACE void __tg_##name(double x, double *sine, double *cosine) { __##name(x, sine, cosine); }
void __sincosf(float x, float *sine, float *cosine);
void __sincos(double x, double *sine, double *cosine);
void __sincospif(float x, float *sine, float *cosine);
void __sincospi(double x, double *sine, double *cosine);
_SYSROOT_SIMD_SINCOS_ONE(sincos)
_SYSROOT_SIMD_SINCOS_ONE(sincospi)

/* The macros <tgmath.h> has no part in. */
#define _SYSROOT_SIMD_GENERIC(name, x) __tg_##name((__typeof__(__tg_promote(x)))(x))
#undef isfinite
#undef isinf
#undef isnan
#undef isnormal
#define isfinite(x) _SYSROOT_SIMD_GENERIC(isfinite, x)
#define isinf(x) _SYSROOT_SIMD_GENERIC(isinf, x)
#define isnan(x) _SYSROOT_SIMD_GENERIC(isnan, x)
#define isnormal(x) _SYSROOT_SIMD_GENERIC(isnormal, x)
#define sinpi(x) _SYSROOT_SIMD_GENERIC(sinpi, x)
#define cospi(x) _SYSROOT_SIMD_GENERIC(cospi, x)
#define tanpi(x) _SYSROOT_SIMD_GENERIC(tanpi, x)
#define exp10(x) _SYSROOT_SIMD_GENERIC(exp10, x)
#define sincos(x, sine, cosine) __tg_sincos((__typeof__(__tg_promote(x)))(x), sine, cosine)
#define sincospi(x, sine, cosine) __tg_sincospi((__typeof__(__tg_promote(x)))(x), sine, cosine)
#endif

#endif
