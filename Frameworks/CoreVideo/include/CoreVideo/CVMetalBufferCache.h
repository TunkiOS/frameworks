#pragma once
#include <os/availability.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVImageBuffer.h>
#include <CoreVideo/CVMetalBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How many seconds a cache keeps a buffer that isn't used.
__attribute__((visibility("default"))) extern const CFStringRef kCVMetalBufferCacheMaximumBufferAgeKey API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
struct __attribute__((objc_bridge(id))) __CVMetalBufferCache;
/// What makes Metal buffers from pictures.
typedef struct __CVMetalBufferCache *CVMetalBufferCacheRef;
/// The Core Foundation type of these caches.
__attribute__((visibility("default"))) extern CFTypeID CVMetalBufferCacheGetTypeID(void) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
#ifdef __OBJC__
@protocol MTLDevice;
/// Makes a cache for a device.
__attribute__((visibility("default"))) extern CVReturn CVMetalBufferCacheCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable cacheAttributes, id<MTLDevice> _Nonnull metalDevice, __attribute__((cf_returns_retained)) CVMetalBufferCacheRef _Nullable * _Nonnull cacheOut) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
#endif
/// Makes a buffer with the pixels of a picture, which has to be in an IOSurface.
__attribute__((visibility("default"))) extern CVReturn CVMetalBufferCacheCreateBufferFromImage(CFAllocatorRef _Nullable allocator, CVMetalBufferCacheRef _Nonnull bufferCache, CVImageBufferRef _Nonnull imageBuffer, __attribute__((cf_returns_retained)) CVMetalBufferRef _Nullable * _Nonnull bufferOut) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
/// Forgets the buffers that are no longer used.
__attribute__((visibility("default"))) extern void CVMetalBufferCacheFlush(CVMetalBufferCacheRef _Nonnull bufferCache, CVOptionFlags options) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
