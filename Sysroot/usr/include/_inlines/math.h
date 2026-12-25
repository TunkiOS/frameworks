/* Inline functions of <math.h>: classification for each floating type, and
 * sine and cosine together. */
#ifndef _SYSROOT_INLINES_MATH_H_
#define _SYSROOT_INLINES_MATH_H_

__BEGIN_DECLS

/* Neither infinite nor a NaN. */
__header_always_inline int __inline_isfinitef(float __x) { return __builtin_isfinite(__x) != 0; }
__header_always_inline int __inline_isfinited(double __x) { return __builtin_isfinite(__x) != 0; }
__header_always_inline int __inline_isfinitel(long double __x) { return __builtin_isfinite(__x) != 0; }

/* Infinite. */
__header_always_inline int __inline_isinff(float __x) { return __builtin_isinf(__x) != 0; }
__header_always_inline int __inline_isinfd(double __x) { return __builtin_isinf(__x) != 0; }
__header_always_inline int __inline_isinfl(long double __x) { return __builtin_isinf(__x) != 0; }

/* A NaN. */
__header_always_inline int __inline_isnanf(float __x) { return __builtin_isnan(__x) != 0; }
__header_always_inline int __inline_isnand(double __x) { return __builtin_isnan(__x) != 0; }
__header_always_inline int __inline_isnanl(long double __x) { return __builtin_isnan(__x) != 0; }

/* Negative, a zero or a NaN with the sign set included. */
__header_always_inline int __inline_signbitf(float __x) { return __builtin_signbit(__x) != 0; }
__header_always_inline int __inline_signbitd(double __x) { return __builtin_signbit(__x) != 0; }
__header_always_inline int __inline_signbitl(long double __x) { return __builtin_signbit(__x) != 0; }

/* Neither zero, subnormal, infinite nor a NaN. */
__header_always_inline int __inline_isnormalf(float __x) { return __builtin_isnormal(__x) != 0; }
__header_always_inline int __inline_isnormald(double __x) { return __builtin_isnormal(__x) != 0; }
__header_always_inline int __inline_isnormall(long double __x) { return __builtin_isnormal(__x) != 0; }

/* Sine and cosine of __x, in one step. */
__header_always_inline void
__sincosf(float __x, float *__sinp, float *__cosp)
{
    const struct __float2 __both = __sincosf_stret(__x);
    *__sinp = __both.__sinval;
    *__cosp = __both.__cosval;
}

/* Sine and cosine of pi times __x, in one step. */
__header_always_inline void
__sincospif(float __x, float *__sinp, float *__cosp)
{
    const struct __float2 __both = __sincospif_stret(__x);
    *__sinp = __both.__sinval;
    *__cosp = __both.__cosval;
}

/* Sine and cosine of __x, in one step. */
__header_always_inline void
__sincos(double __x, double *__sinp, double *__cosp)
{
    const struct __double2 __both = __sincos_stret(__x);
    *__sinp = __both.__sinval;
    *__cosp = __both.__cosval;
}

/* Sine and cosine of pi times __x, in one step. */
__header_always_inline void
__sincospi(double __x, double *__sinp, double *__cosp)
{
    const struct __double2 __both = __sincospi_stret(__x);
    *__sinp = __both.__sinval;
    *__cosp = __both.__cosval;
}

__END_DECLS

#endif
