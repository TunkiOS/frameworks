#pragma once
#include <os/availability.h>
#include <vecLib/LinearAlgebra/object.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_solve(la_object_t _Nonnull matrix_system, la_object_t _Nonnull obj_rhs);

#ifdef __cplusplus
}
#endif
