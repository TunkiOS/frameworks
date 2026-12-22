#pragma once
#include <os/availability.h>
#include <Security/SecTransform.h>

#ifdef __cplusplus
extern "C" {
#endif

SecTransformRef _Nonnull SecTransformCreateReadTransformWithReadStream(CFReadStreamRef _Nonnull inputStream) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);

#ifdef __cplusplus
}
#endif
