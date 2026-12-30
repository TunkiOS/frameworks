/* Real functions: C11 7.12, math(3), and POSIX's constants. */
#ifndef _SYSROOT_MATH_H
#define _SYSROOT_MATH_H

#include <sys/cdefs.h>

/* The types float and double expressions are evaluated in: their own. */
typedef float float_t;
typedef double double_t;

#undef INFINITY
#undef NAN
#define INFINITY __builtin_inff()
#define NAN __builtin_nanf("")
#define HUGE_VALF __builtin_huge_valf()
#define HUGE_VAL __builtin_huge_val()
#define HUGE_VALL __builtin_huge_vall()
/* The largest finite float, by the name POSIX has for it here. */
#define MAXFLOAT __FLT_MAX__

/* Errors raise floating-point exceptions and leave errno alone. */
#define MATH_ERRNO 1
#define MATH_ERREXCEPT 2
#define math_errhandling __math_errhandling()

/* What ilogb returns for zero and for a NaN. */
#define FP_ILOGB0 (-__INT_MAX__ - 1)
#define FP_ILOGBNAN (-__INT_MAX__ - 1)

/* Where fma is one instruction. */
#if defined(__arm64__)
#define FP_FAST_FMAF 1
#define FP_FAST_FMA 1
#define FP_FAST_FMAL 1
#elif defined(__FMA__)
#define FP_FAST_FMAF 1
#define FP_FAST_FMA 1
#endif

/* Constants, to more digits than a double holds. */
#define M_E 2.71828182845904523536
#define M_LOG2E 1.44269504088896340736
#define M_LOG10E 0.434294481903251827651
#define M_LN2 0.693147180559945309417
#define M_LN10 2.30258509299404568402
#define M_PI 3.14159265358979323846
#define M_PI_2 1.57079632679489661923
#define M_PI_4 0.785398163397448309616
#define M_1_PI 0.318309886183790671538
#define M_2_PI 0.636619772367581343076
#define M_2_SQRTPI 1.12837916709551257390
#define M_SQRT2 1.41421356237309504880
#define M_SQRT1_2 0.707106781186547524401

/* fpclassify's classes. */
#define FP_NAN 1
#define FP_INFINITE 2
#define FP_ZERO 3
#define FP_NORMAL 4
#define FP_SUBNORMAL 5

/* Classification. The compiler does it, for any real floating type; the
 * conditional leaves such a value alone and makes a float of an integer,
 * which programs also pass. */
#define _SYSROOT_REAL(x) (1 ? (x) : 0.0f)
#define fpclassify(x) \
    __builtin_fpclassify(FP_NAN, FP_INFINITE, FP_NORMAL, FP_SUBNORMAL, FP_ZERO, _SYSROOT_REAL(x))
#define isfinite(x) __builtin_isfinite(_SYSROOT_REAL(x))
#define isinf(x) __builtin_isinf(_SYSROOT_REAL(x))
#define isnan(x) __builtin_isnan(_SYSROOT_REAL(x))
#define isnormal(x) __builtin_isnormal(_SYSROOT_REAL(x))
#define signbit(x) __builtin_signbit(_SYSROOT_REAL(x))

/* Comparison that raises nothing for a NaN. */
#define isgreater(x, y) __builtin_isgreater(x, y)
#define isgreaterequal(x, y) __builtin_isgreaterequal(x, y)
#define isless(x, y) __builtin_isless(x, y)
#define islessequal(x, y) __builtin_islessequal(x, y)
#define islessgreater(x, y) __builtin_islessgreater(x, y)
#define isunordered(x, y) __builtin_isunordered(x, y)

/* A function on one value, or on two, in its three precisions. */
#define _SYSROOT_MATH_1(name) \
    float name##f(float x);   \
    double name(double x);    \
    long double name##l(long double x)
#define _SYSROOT_MATH_2(name)        \
    float name##f(float x, float y); \
    double name(double x, double y); \
    long double name##l(long double x, long double y)

__BEGIN_DECLS

int __math_errhandling(void);

/* Trigonometric and hyperbolic. */
_SYSROOT_MATH_1(sin);
_SYSROOT_MATH_1(cos);
_SYSROOT_MATH_1(tan);
_SYSROOT_MATH_1(asin);
_SYSROOT_MATH_1(acos);
_SYSROOT_MATH_1(atan);
_SYSROOT_MATH_2(atan2);
_SYSROOT_MATH_1(sinh);
_SYSROOT_MATH_1(cosh);
_SYSROOT_MATH_1(tanh);
_SYSROOT_MATH_1(asinh);
_SYSROOT_MATH_1(acosh);
_SYSROOT_MATH_1(atanh);

/* Exponentials, logarithms, powers and roots. */
_SYSROOT_MATH_1(exp);
_SYSROOT_MATH_1(exp2);
_SYSROOT_MATH_1(expm1);
_SYSROOT_MATH_1(log);
_SYSROOT_MATH_1(log2);
_SYSROOT_MATH_1(log10);
_SYSROOT_MATH_1(log1p);
_SYSROOT_MATH_2(pow);
_SYSROOT_MATH_2(hypot);
_SYSROOT_MATH_1(sqrt);
_SYSROOT_MATH_1(cbrt);
/* Ten to a power: macOS's own, beside the standard's. */
float __exp10f(float x);
double __exp10(double x);

/* Error, gamma and Bessel functions. */
_SYSROOT_MATH_1(erf);
_SYSROOT_MATH_1(erfc);
_SYSROOT_MATH_1(tgamma);
_SYSROOT_MATH_1(lgamma);
/* These give the sign apart. A C program asks for them with _REENTRANT, as
 * lgamma(3) says; Swift has them without asking. */
#if defined(_REENTRANT) || defined(__swift__)
float lgammaf_r(float x, int *sign);
double lgamma_r(double x, int *sign);
long double lgammal_r(long double x, int *sign);
#endif
double j0(double x);
double j1(double x);
double jn(int order, double x);
double y0(double x);
double y1(double x);
double yn(int order, double x);

/* Rounding to an integer. */
_SYSROOT_MATH_1(ceil);
_SYSROOT_MATH_1(floor);
_SYSROOT_MATH_1(trunc);
_SYSROOT_MATH_1(round);
_SYSROOT_MATH_1(rint);
_SYSROOT_MATH_1(nearbyint);
long lrintf(float x);
long lrint(double x);
long lrintl(long double x);
long lroundf(float x);
long lround(double x);
long lroundl(long double x);
long long llrintf(float x);
long long llrint(double x);
long long llrintl(long double x);
long long llroundf(float x);
long long llround(double x);
long long llroundl(long double x);

/* Remainders and differences. */
_SYSROOT_MATH_2(fmod);
_SYSROOT_MATH_2(remainder);
float remquof(float x, float y, int *quotient);
double remquo(double x, double y, int *quotient);
long double remquol(long double x, long double y, int *quotient);
_SYSROOT_MATH_2(fdim);
_SYSROOT_MATH_2(fmax);
_SYSROOT_MATH_2(fmin);
float fmaf(float x, float y, float z);
double fma(double x, double y, double z);
long double fmal(long double x, long double y, long double z);

/* The parts of a number. */
_SYSROOT_MATH_1(fabs);
_SYSROOT_MATH_2(copysign);
_SYSROOT_MATH_1(logb);
int ilogbf(float x);
int ilogb(double x);
int ilogbl(long double x);
float frexpf(float x, int *exponent);
double frexp(double x, int *exponent);
long double frexpl(long double x, int *exponent);
float ldexpf(float x, int exponent);
double ldexp(double x, int exponent);
long double ldexpl(long double x, int exponent);
float scalbnf(float x, int exponent);
double scalbn(double x, int exponent);
long double scalbnl(long double x, int exponent);
float scalblnf(float x, long exponent);
double scalbln(double x, long exponent);
long double scalblnl(long double x, long exponent);
float modff(float x, float *whole);
double modf(double x, double *whole);
long double modfl(long double x, long double *whole);

/* Neighbours, and a NaN with a payload. */
_SYSROOT_MATH_2(nextafter);
float nexttowardf(float x, long double y);
double nexttoward(double x, long double y);
long double nexttowardl(long double x, long double y);
float nanf(const char *payload);
double nan(const char *payload);
long double nanl(const char *payload);

__END_DECLS

#endif
