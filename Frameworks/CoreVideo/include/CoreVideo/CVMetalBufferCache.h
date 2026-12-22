#pragma once
#include <os/availability.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVImageBuffer.h>
#include <CoreVideo/CVMetalBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CFStringRef kCVMetalBufferCacheMaximumBufferAgeKey API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
struct __attribute__((objc_bridge(id))) __CVMetalBufferCache;
typedef struct __CVMetalBufferCache *CVMetalBufferCacheRef;
__attribute__((visibility("default"))) extern CFTypeID CVMetalBufferCacheGetTypeID(void) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
#ifdef __OBJC__
@protocol MTLDevice;
__attribute__((visibility("default"))) extern CVReturn CVMetalBufferCacheCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable cacheAttributes, id<MTLDevice> _Nonnull metalDevice, __attribute__((cf_returns_retained)) CVMetalBufferCacheRef _Nullable * _Nonnull cacheOut) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
#endif
__attribute__((visibility("default"))) extern CVReturn CVMetalBufferCacheCreateBufferFromImage(CFAllocatorRef _Nullable allocator, CVMetalBufferCacheRef _Nonnull bufferCache, CVImageBufferRef _Nonnull imageBuffer, __attribute__((cf_returns_retained)) CVMetalBufferRef _Nullable * _Nonnull bufferOut) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern void CVMetalBufferCacheFlush(CVMetalBufferCacheRef _Nonnull bufferCache, CVOptionFlags options) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
