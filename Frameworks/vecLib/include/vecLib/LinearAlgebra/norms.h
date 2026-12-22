#pragma once
#include <os/availability.h>
#include <vecLib/LinearAlgebra/object.h>

#define LA_L1_NORM 1
#define LA_L2_NORM 2
#define LA_LINF_NORM 3

typedef unsigned long la_norm_t;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern float la_norm_as_float(la_object_t _Nonnull vector, la_norm_t vector_norm);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern double la_norm_as_double(la_object_t _Nonnull vector, la_norm_t vector_norm);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_normalized_vector(la_object_t _Nonnull vector, la_norm_t vector_norm);

#ifdef __cplusplus
}
#endif
