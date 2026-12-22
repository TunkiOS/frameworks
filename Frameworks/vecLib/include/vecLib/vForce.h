#pragma once
#include <os/availability.h>

typedef _Complex float __float_complex_t;
typedef _Complex double __double_complex_t;

#include <math.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

void vvrecf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvrec(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvdivf(float * _Nonnull, const float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvdiv(double * _Nonnull, const double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvsqrtf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvsqrt(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvcbrtf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.10), ios(8.0));
void vvcbrt(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.10), ios(8.0));
void vvrsqrtf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvrsqrt(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvexpf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvexp(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvexp2f(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvexp2(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvexpm1f(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.5), ios(5.0));
void vvexpm1(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvlogf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvlog(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvlog10f(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvlog10(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvlog1pf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.5), ios(5.0));
void vvlog1p(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvlog2f(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvlog2(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvlogbf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.5), ios(5.0));
void vvlogb(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvfabsf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvfabs(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvpowf(float * _Nonnull, const float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvpow(double * _Nonnull, const double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvpowsf(float * _Nonnull, const float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.9), ios(6.0));
void vvpows(double * _Nonnull, const double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.9), ios(6.0));
void vvsinf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvsin(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvcosf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvcos(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvtanf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvtan(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvasinf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvasin(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvacosf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvacos(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvatanf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvatan(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvatan2f(float * _Nonnull, const float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvatan2(double * _Nonnull, const double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvsincosf(float * _Nonnull, float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvsincos(double * _Nonnull, double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvcosisinf(__float_complex_t * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvcosisin(__double_complex_t * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvsinhf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvsinh(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvcoshf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvcosh(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvtanhf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvtanh(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvasinhf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvasinh(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvacoshf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvacosh(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvatanhf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvatanh(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvintf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvint(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvnintf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvnint(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvceilf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvceil(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvfloorf(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvfloor(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.4), ios(5.0));
void vvfmodf(float * _Nonnull, const float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.5), ios(5.0));
void vvfmod(double * _Nonnull, const double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvremainderf(float * _Nonnull, const float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.5), ios(5.0));
void vvremainder(double * _Nonnull, const double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvcopysignf(float * _Nonnull, const float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.5), ios(5.0));
void vvcopysign(double * _Nonnull, const double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvnextafterf(float * _Nonnull, const float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.5), ios(5.0));
void vvnextafter(double * _Nonnull, const double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvsinpif(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvsinpi(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvcospif(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvcospi(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvtanpif(float * _Nonnull, const float * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));
void vvtanpi(double * _Nonnull, const double * _Nonnull, const int * _Nonnull) API_AVAILABLE(macos(10.7), ios(5.0));

#ifdef __cplusplus
}
#endif
