// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

la_object_t _Nonnull la_matrix_from_splat(la_object_t _Nonnull splat, la_count_t matrix_rows, la_count_t matrix_cols) { Stop(__func__); }
la_object_t _Nonnull la_splat_from_double(double scalar_value, la_attribute_t attributes) { Stop(__func__); }
la_object_t _Nonnull la_splat_from_float(float scalar_value, la_attribute_t attributes) { Stop(__func__); }
la_object_t _Nonnull la_splat_from_matrix_element(la_object_t _Nonnull matrix, la_index_t matrix_row, la_index_t matrix_col) { Stop(__func__); }
la_object_t _Nonnull la_splat_from_vector_element(la_object_t _Nonnull vector, la_index_t vector_index) { Stop(__func__); }
la_object_t _Nonnull la_vector_from_splat(la_object_t _Nonnull splat, la_count_t vector_length) { Stop(__func__); }
