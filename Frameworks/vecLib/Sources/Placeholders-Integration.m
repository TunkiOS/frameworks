// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

double quadrature_integrate(const quadrature_integrate_function * _Nonnull __f, double __a, double __b, const quadrature_integrate_options * _Nonnull options, quadrature_status * _Nullable status, double * _Nullable abs_error, size_t workspace_size, void *restrict _Nullable workspace) { Stop(__func__); }
