#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMFormatDescription.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((cf_returns_retained)) extern CFStringRef _Nullable MTCopyLocalizedNameForMediaType(CMMediaType mediaType) API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
__attribute__((cf_returns_retained)) extern CFStringRef _Nullable MTCopyLocalizedNameForMediaSubType(CMMediaType mediaType, FourCharCode mediaSubType) API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
