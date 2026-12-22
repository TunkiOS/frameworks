// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

la_object_t _Nonnull la_diagonal_matrix_from_vector(la_object_t _Nonnull vector, la_index_t matrix_diagonal) { Stop(__func__); }
la_object_t _Nonnull la_identity_matrix(la_count_t matrix_size, la_scalar_type_t scalar_type, la_attribute_t attributes) { Stop(__func__); }
la_count_t la_matrix_cols(la_object_t _Nonnull matrix) { Stop(__func__); }
la_object_t _Nonnull la_matrix_from_double_buffer(const double * _Nonnull buffer, la_count_t matrix_rows, la_count_t matrix_cols, la_count_t matrix_row_stride, la_hint_t matrix_hint, la_attribute_t attributes) { Stop(__func__); }
la_object_t _Nonnull la_matrix_from_double_buffer_nocopy(double * _Nonnull buffer, la_count_t matrix_rows, la_count_t matrix_cols, la_count_t matrix_row_stride, la_hint_t matrix_hint, la_deallocator_t _Nullable deallocator, la_attribute_t attributes) { Stop(__func__); }
la_object_t _Nonnull la_matrix_from_float_buffer(const float * _Nonnull buffer, la_count_t matrix_rows, la_count_t matrix_cols, la_count_t matrix_row_stride, la_hint_t matrix_hint, la_attribute_t attributes) { Stop(__func__); }
la_object_t _Nonnull la_matrix_from_float_buffer_nocopy(float * _Nonnull buffer, la_count_t matrix_rows, la_count_t matrix_cols, la_count_t matrix_row_stride, la_hint_t matrix_hint, la_deallocator_t _Nullable deallocator, la_attribute_t attributes) { Stop(__func__); }
la_count_t la_matrix_rows(la_object_t _Nonnull matrix) { Stop(__func__); }
la_object_t _Nonnull la_matrix_slice(la_object_t _Nonnull matrix, la_index_t matrix_first_row, la_index_t matrix_first_col, la_index_t matrix_row_stride, la_index_t matrix_col_stride, la_count_t slice_rows, la_count_t slice_cols) { Stop(__func__); }
la_status_t la_matrix_to_double_buffer(double * _Nonnull buffer, la_count_t buffer_row_stride, la_object_t _Nonnull matrix) { Stop(__func__); }
la_status_t la_matrix_to_float_buffer(float * _Nonnull buffer, la_count_t buffer_row_stride, la_object_t _Nonnull matrix) { Stop(__func__); }
la_object_t _Nonnull la_vector_from_matrix_col(la_object_t _Nonnull matrix, la_count_t matrix_col) { Stop(__func__); }
la_object_t _Nonnull la_vector_from_matrix_diagonal(la_object_t _Nonnull matrix, la_index_t matrix_diagonal) { Stop(__func__); }
la_object_t _Nonnull la_vector_from_matrix_row(la_object_t _Nonnull matrix, la_count_t matrix_row) { Stop(__func__); }
