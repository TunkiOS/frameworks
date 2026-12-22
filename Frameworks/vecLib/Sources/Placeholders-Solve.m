// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

__attribute__((overloadable)) int SparseGetInertia(SparseOpaqueFactorization_Float Factored, int * _Nonnull num_positive, int * _Nonnull num_zero, int * _Nonnull num_negative) { Stop(__func__); }
__attribute__((overloadable)) int SparseGetInertia(SparseOpaqueFactorization_Double Factored, int * _Nonnull num_positive, int * _Nonnull num_zero, int * _Nonnull num_negative) { Stop(__func__); }
__attribute__((overloadable)) int SparseGetInertia(SparseOpaqueFactorization_Complex_Float Factored, int * _Nonnull num_positive, int * _Nonnull num_zero, int * _Nonnull num_negative) { Stop(__func__); }
__attribute__((overloadable)) int SparseGetInertia(SparseOpaqueFactorization_Complex_Double Factored, int * _Nonnull num_positive, int * _Nonnull num_zero, int * _Nonnull num_negative) { Stop(__func__); }
