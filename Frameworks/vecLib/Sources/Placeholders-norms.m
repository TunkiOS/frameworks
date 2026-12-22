// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

double la_norm_as_double(la_object_t _Nonnull vector, la_norm_t vector_norm) { Stop(__func__); }
float la_norm_as_float(la_object_t _Nonnull vector, la_norm_t vector_norm) { Stop(__func__); }
la_object_t _Nonnull la_normalized_vector(la_object_t _Nonnull vector, la_norm_t vector_norm) { Stop(__func__); }
