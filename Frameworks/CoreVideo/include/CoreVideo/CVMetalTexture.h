#pragma once
#include <os/availability.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVImageBuffer.h>
#include <CoreFoundation/CoreFoundation.h>
#include <stddef.h>
#include <stdint.h>
#ifdef __OBJC__

@protocol MTLTexture;
typedef CVImageBufferRef CVMetalTextureRef;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
__attribute__((visibility("default"))) extern CFTypeID CVMetalTextureGetTypeID(void) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern id<MTLTexture> _Nullable CVMetalTextureGetTexture(CVMetalTextureRef _Nonnull image) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern Boolean CVMetalTextureIsFlipped(CVMetalTextureRef _Nonnull image) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern void CVMetalTextureGetCleanTexCoords(CVMetalTextureRef _Nonnull image, float lowerLeft[_Nonnull 2], float lowerRight[_Nonnull 2], float upperRight[_Nonnull 2], float upperLeft[_Nonnull 2]) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
#endif
__attribute__((visibility("default"))) extern const CFStringRef kCVMetalTextureUsage API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVMetalTextureStorageMode API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
