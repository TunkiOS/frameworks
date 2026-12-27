#pragma once
#include <os/availability.h>
#include <stddef.h>
#include <Availability.h>
#include <vecLib/Quadrature/Quadrature.h>

typedef void (*quadrature_function_array)(void * _Null_unspecified, size_t, const double * _Nonnull, double * _Nonnull);

typedef enum {
    QUADRATURE_INTEGRATE_QNG,
    QUADRATURE_INTEGRATE_QAG,
    QUADRATURE_INTEGRATE_QAGS
} quadrature_integrator;

#define QUADRATURE_INTEGRATE_QAG_WORKSPACE_PER_INTERVAL 32
#define QUADRATURE_INTEGRATE_QAGS_WORKSPACE_PER_INTERVAL 152

typedef struct {
    quadrature_function_array _Nonnull fun;
    void * _Null_unspecified fun_arg;
} quadrature_integrate_function;

typedef struct {
    quadrature_integrator integrator;
    double abs_tolerance;
    double rel_tolerance;
    size_t qag_points_per_interval;
    size_t max_intervals;
} quadrature_integrate_options;

#ifdef __cplusplus
extern "C" {
#endif

extern double quadrature_integrate(const quadrature_integrate_function * _Nonnull __f, double __a, double __b, const quadrature_integrate_options * _Nonnull options, quadrature_status * _Nullable status, double * _Nullable abs_error, size_t workspace_size, void *__restrict _Nullable workspace) API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));

#ifdef __cplusplus
}
#endif
