#pragma once
#include <os/availability.h>
#include <vecLib/LinearAlgebra/object.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_splat_from_float(float scalar_value, la_attribute_t attributes);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_splat_from_double(double scalar_value, la_attribute_t attributes);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_splat_from_vector_element(la_object_t _Nonnull vector, la_index_t vector_index);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_splat_from_matrix_element(la_object_t _Nonnull matrix, la_index_t matrix_row, la_index_t matrix_col);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_vector_from_splat(la_object_t _Nonnull splat, la_count_t vector_length);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_matrix_from_splat(la_object_t _Nonnull splat, la_count_t matrix_rows, la_count_t matrix_cols);

#ifdef __cplusplus
}
#endif
