// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

la_object_t _Nonnull la_difference(la_object_t _Nonnull obj_left, la_object_t _Nonnull obj_right) { Stop(__func__); }
la_object_t _Nonnull la_elementwise_product(la_object_t _Nonnull obj_left, la_object_t _Nonnull obj_right) { Stop(__func__); }
la_object_t _Nonnull la_inner_product(la_object_t _Nonnull vector_left, la_object_t _Nonnull vector_right) { Stop(__func__); }
la_object_t _Nonnull la_matrix_product(la_object_t _Nonnull matrix_left, la_object_t _Nonnull matrix_right) { Stop(__func__); }
la_object_t _Nonnull la_outer_product(la_object_t _Nonnull vector_left, la_object_t _Nonnull vector_right) { Stop(__func__); }
la_object_t _Nonnull la_scale_with_double(la_object_t _Nonnull matrix, double scalar) { Stop(__func__); }
la_object_t _Nonnull la_scale_with_float(la_object_t _Nonnull matrix, float scalar) { Stop(__func__); }
la_object_t _Nonnull la_sum(la_object_t _Nonnull obj_left, la_object_t _Nonnull obj_right) { Stop(__func__); }
la_object_t _Nonnull la_transpose(la_object_t _Nonnull matrix) { Stop(__func__); }
