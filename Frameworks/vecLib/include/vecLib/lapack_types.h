#pragma once
#include <os/availability.h>
#include <complex.h>

typedef _Complex float __LAPACK_float_complex;
typedef _Complex double __LAPACK_double_complex;
typedef int __LAPACK_int;
typedef int __LAPACK_bool;
typedef __LAPACK_bool (*__LAPACK_sgees_func_ptr)(float *, float *);
typedef __LAPACK_bool (*__LAPACK_sgges_func_ptr)(float *, float *, float *);
typedef __LAPACK_bool (*__LAPACK_dgees_func_ptr)(double *, double *);
typedef __LAPACK_bool (*__LAPACK_dgges_func_ptr)(double *, double *, double *);
typedef __LAPACK_bool (*__LAPACK_cgees_func_ptr)(__LAPACK_float_complex *);
typedef __LAPACK_bool (*__LAPACK_cgges_func_ptr)(__LAPACK_float_complex *, __LAPACK_float_complex *);
typedef __LAPACK_bool (*__LAPACK_zgees_func_ptr)(__LAPACK_double_complex *);
typedef __LAPACK_bool (*__LAPACK_zgges_func_ptr)(__LAPACK_double_complex *, __LAPACK_double_complex *);
