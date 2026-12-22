#pragma once
#include <os/availability.h>
#include <vecLib/LinearAlgebra/base.h>
#ifdef __OBJC__

@protocol OS_la_object <NSObject>
@end

typedef NSObject<OS_la_object> *la_object_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct la_s;
typedef struct la_s *la_object_t;
#endif
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_object_t _Nonnull la_retain(la_object_t _Nonnull object);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern void la_release(la_object_t _Nonnull object);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern void la_add_attributes(la_object_t _Nonnull object, la_attribute_t attributes);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern void la_remove_attributes(la_object_t _Nonnull object, la_attribute_t attributes);
__attribute__((visibility("default"))) __attribute__((nothrow)) API_DEPRECATED("No longer supported.", macos(10.10, 11.0), ios(8.0, 14.0), watchos(1.0, 7.0), tvos(8.0, 14.0)) extern la_status_t la_status(la_object_t _Nonnull object);

#ifdef __cplusplus
}
#endif
