/* Function-like macros of <math.h>: the C standard's classification and
 * comparison macros, by the compiler's builtins. */
#ifndef _SYSROOT_MACROS_MATH_H_
#define _SYSROOT_MACROS_MATH_H_

/* x as a real floating value. The conditional never picks 0.0f: it only lends
 * its type, so that an integer becomes a float and a floating x keeps its
 * type and value. */
#define __sysroot_real(x) (1 ? (x) : 0.0f)

#define fpclassify(x) \
    __builtin_fpclassify(FP_NAN, FP_INFINITE, FP_NORMAL, FP_SUBNORMAL, FP_ZERO, __sysroot_real(x))
#define isnormal(x) __builtin_isnormal(__sysroot_real(x))
#define isfinite(x) __builtin_isfinite(__sysroot_real(x))
#define isinf(x) __builtin_isinf(__sysroot_real(x))
#define isnan(x) __builtin_isnan(__sysroot_real(x))
#define signbit(x) __builtin_signbit(__sysroot_real(x))

/* Comparisons that raise no exception for a quiet NaN. */
#define isgreater(x, y) __builtin_isgreater(x, y)
#define isgreaterequal(x, y) __builtin_isgreaterequal(x, y)
#define isless(x, y) __builtin_isless(x, y)
#define islessequal(x, y) __builtin_islessequal(x, y)
#define islessgreater(x, y) __builtin_islessgreater(x, y)
#define isunordered(x, y) __builtin_isunordered(x, y)

#endif
