#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecEncodeTransform.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef _Nonnull kSecDecodeTypeAttribute;
SecTransformRef _Nullable SecDecodeTransformCreate(CFTypeRef _Nonnull DecodeType, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
