#pragma once
#include <os/availability.h>
#include <vecLib/LinearAlgebra/object.h>

#define LA_NO_HINT (0U)
#define LA_SHAPE_DIAGONAL (1U << 0)
#define LA_SHAPE_LOWER_TRIANGULAR (1U << 1)
#define LA_SHAPE_UPPER_TRIANGULAR (1U << 2)
#define LA_FEATURE_SYMMETRIC (1U << 16)
#define LA_FEATURE_POSITIVE_DEFINITE (1U << 17)
#define LA_FEATURE_DIAGONALLY_DOMINANT (1U << 18)

typedef unsigned long la_hint_t;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_matrix_from_float_buffer(const float * _Nonnull buffer, la_count_t matrix_rows, la_count_t matrix_cols, la_count_t matrix_row_stride, la_hint_t matrix_hint, la_attribute_t attributes);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_matrix_from_double_buffer(const double * _Nonnull buffer, la_count_t matrix_rows, la_count_t matrix_cols, la_count_t matrix_row_stride, la_hint_t matrix_hint, la_attribute_t attributes);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_matrix_from_float_buffer_nocopy(float * _Nonnull buffer, la_count_t matrix_rows, la_count_t matrix_cols, la_count_t matrix_row_stride, la_hint_t matrix_hint, la_deallocator_t _Nullable deallocator, la_attribute_t attributes);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_matrix_from_double_buffer_nocopy(double * _Nonnull buffer, la_count_t matrix_rows, la_count_t matrix_cols, la_count_t matrix_row_stride, la_hint_t matrix_hint, la_deallocator_t _Nullable deallocator, la_attribute_t attributes);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_status_t la_matrix_to_float_buffer(float * _Nonnull buffer, la_count_t buffer_row_stride, la_object_t _Nonnull matrix);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_status_t la_matrix_to_double_buffer(double * _Nonnull buffer, la_count_t buffer_row_stride, la_object_t _Nonnull matrix);
__attribute__((visibility("default"))) __attribute__((nothrow)) __attribute__((const)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_count_t la_matrix_rows(la_object_t _Nonnull matrix);
__attribute__((visibility("default"))) __attribute__((nothrow)) __attribute__((const)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_count_t la_matrix_cols(la_object_t _Nonnull matrix);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_matrix_slice(la_object_t _Nonnull matrix, la_index_t matrix_first_row, la_index_t matrix_first_col, la_index_t matrix_row_stride, la_index_t matrix_col_stride, la_count_t slice_rows, la_count_t slice_cols);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_identity_matrix(la_count_t matrix_size, la_scalar_type_t scalar_type, la_attribute_t attributes);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_diagonal_matrix_from_vector(la_object_t _Nonnull vector, la_index_t matrix_diagonal);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_vector_from_matrix_row(la_object_t _Nonnull matrix, la_count_t matrix_row);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_vector_from_matrix_col(la_object_t _Nonnull matrix, la_count_t matrix_col);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_vector_from_matrix_diagonal(la_object_t _Nonnull matrix, la_index_t matrix_diagonal);

#ifdef __cplusplus
}
#endif
