#pragma once
#include <os/availability.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVBuffer.h>
#include <CoreVideo/CVMetalTexture.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How many seconds a cache keeps a texture that isn't used.
__attribute__((visibility("default"))) extern const CFStringRef kCVMetalTextureCacheMaximumTextureAgeKey API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif

#ifdef __OBJC__

#include <Metal/MTLPixelFormat.h>

@protocol MTLDevice;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
struct __attribute__((objc_bridge(id))) __CVMetalTextureCache;
/// What makes Metal textures from pictures.
typedef struct __CVMetalTextureCache *CVMetalTextureCacheRef;
/// The Core Foundation type of these caches.
__attribute__((visibility("default"))) extern CFTypeID CVMetalTextureCacheGetTypeID(void) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// Makes a cache for a device.
__attribute__((visibility("default"))) extern CVReturn CVMetalTextureCacheCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable cacheAttributes, id<MTLDevice> _Nonnull metalDevice, CFDictionaryRef _Nullable textureAttributes, __attribute__((cf_returns_retained)) CVMetalTextureCacheRef _Nullable * _Nonnull cacheOut) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// Makes a texture with the pixels of a picture or of one of its planes. The picture has to be in an IOSurface.
__attribute__((visibility("default"))) extern CVReturn CVMetalTextureCacheCreateTextureFromImage(CFAllocatorRef _Nullable allocator, CVMetalTextureCacheRef _Nonnull textureCache, CVImageBufferRef _Nonnull sourceImage, CFDictionaryRef _Nullable textureAttributes, MTLPixelFormat pixelFormat, size_t width, size_t height, size_t planeIndex, __attribute__((cf_returns_retained)) CVMetalTextureRef _Nullable * _Nonnull textureOut) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// Forgets the textures that are no longer used.
__attribute__((visibility("default"))) extern void CVMetalTextureCacheFlush(CVMetalTextureCacheRef _Nonnull textureCache, CVOptionFlags options) API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos);
#endif

#ifdef __cplusplus
}
#endif
