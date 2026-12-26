/* Complex arithmetic: C11 7.3, complex(3). Each function has a float form
 * (...f) and a long double one (...l). */
#ifndef _SYSROOT_COMPLEX_H
#define _SYSROOT_COMPLEX_H

#include <sys/cdefs.h>

#define complex _Complex
#define _Complex_I (__extension__ 1.0iF)
#define I _Complex_I

/* A value from its parts, where x + y * I would lose an infinity, a NaN or
 * the sign of a zero. */
#define CMPLX(real, imaginary) __builtin_complex((double)(real), (double)(imaginary))
#define CMPLXF(real, imaginary) __builtin_complex((float)(real), (float)(imaginary))
#define CMPLXL(real, imaginary) __builtin_complex((long double)(real), (long double)(imaginary))

__BEGIN_DECLS

/* Parts. */
float crealf(float _Complex z);
double creal(double _Complex z);
long double creall(long double _Complex z);
float cimagf(float _Complex z);
double cimag(double _Complex z);
long double cimagl(long double _Complex z);
float cabsf(float _Complex z);
double cabs(double _Complex z);
long double cabsl(long double _Complex z);
float cargf(float _Complex z);
double carg(double _Complex z);
long double cargl(long double _Complex z);
float _Complex conjf(float _Complex z);
double _Complex conj(double _Complex z);
long double _Complex conjl(long double _Complex z);
float _Complex cprojf(float _Complex z);
double _Complex cproj(double _Complex z);
long double _Complex cprojl(long double _Complex z);

/* Exponentials and powers. */
float _Complex cexpf(float _Complex z);
double _Complex cexp(double _Complex z);
long double _Complex cexpl(long double _Complex z);
float _Complex clogf(float _Complex z);
double _Complex clog(double _Complex z);
long double _Complex clogl(long double _Complex z);
float _Complex cpowf(float _Complex z, float _Complex w);
double _Complex cpow(double _Complex z, double _Complex w);
long double _Complex cpowl(long double _Complex z, long double _Complex w);
float _Complex csqrtf(float _Complex z);
double _Complex csqrt(double _Complex z);
long double _Complex csqrtl(long double _Complex z);

/* Trigonometry. */
float _Complex csinf(float _Complex z);
double _Complex csin(double _Complex z);
long double _Complex csinl(long double _Complex z);
float _Complex ccosf(float _Complex z);
double _Complex ccos(double _Complex z);
long double _Complex ccosl(long double _Complex z);
float _Complex ctanf(float _Complex z);
double _Complex ctan(double _Complex z);
long double _Complex ctanl(long double _Complex z);
float _Complex casinf(float _Complex z);
double _Complex casin(double _Complex z);
long double _Complex casinl(long double _Complex z);
float _Complex cacosf(float _Complex z);
double _Complex cacos(double _Complex z);
long double _Complex cacosl(long double _Complex z);
float _Complex catanf(float _Complex z);
double _Complex catan(double _Complex z);
long double _Complex catanl(long double _Complex z);

/* Hyperbolic functions. */
float _Complex csinhf(float _Complex z);
double _Complex csinh(double _Complex z);
long double _Complex csinhl(long double _Complex z);
float _Complex ccoshf(float _Complex z);
double _Complex ccosh(double _Complex z);
long double _Complex ccoshl(long double _Complex z);
float _Complex ctanhf(float _Complex z);
double _Complex ctanh(double _Complex z);
long double _Complex ctanhl(long double _Complex z);
float _Complex casinhf(float _Complex z);
double _Complex casinh(double _Complex z);
long double _Complex casinhl(long double _Complex z);
float _Complex cacoshf(float _Complex z);
double _Complex cacosh(double _Complex z);
long double _Complex cacoshl(long double _Complex z);
float _Complex catanhf(float _Complex z);
double _Complex catanh(double _Complex z);
long double _Complex catanhl(long double _Complex z);

__END_DECLS

#endif
