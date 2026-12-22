#pragma once
#include <os/availability.h>
#include <vecLib/LinearAlgebra/object.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_status_t la_vector_to_float_buffer(float * _Nonnull buffer, la_index_t buffer_stride, la_object_t _Nonnull vector);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_status_t la_vector_to_double_buffer(double * _Nonnull buffer, la_index_t buffer_stride, la_object_t _Nonnull vector);
__attribute__((visibility("default"))) __attribute__((nothrow)) __attribute__((const)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_count_t la_vector_length(la_object_t _Nonnull vector);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_vector_slice(la_object_t _Nonnull vector, la_index_t vector_first, la_index_t vector_stride, la_count_t slice_length);

#ifdef __cplusplus
}
#endif
