#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
#include <os/availability.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVBuffer.h>
#include <CoreVideo/CVOpenGLTexture.h>
#include <OpenGL/OpenGL.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __CVOpenGLTextureCache;
/// What makes OpenGL textures from pictures.
typedef struct __CVOpenGLTextureCache *CVOpenGLTextureCacheRef;
/// How colors that pixels share are spread over them.
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLTextureCacheChromaSamplingModeKey API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// As the cache thinks best.
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLTextureCacheChromaSamplingModeAutomatic API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// As well as possible.
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLTextureCacheChromaSamplingModeHighestQuality API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// As fast as possible.
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLTextureCacheChromaSamplingModeBestPerformance API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// The Core Foundation type of these caches.
__attribute__((visibility("default"))) extern CFTypeID CVOpenGLTextureCacheGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Keeps a cache, and returns it.
__attribute__((visibility("default"))) extern CVOpenGLTextureCacheRef _Nullable CVOpenGLTextureCacheRetain(CVOpenGLTextureCacheRef _Nullable textureCache) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Lets go of a cache.
__attribute__((visibility("default"))) extern void CVOpenGLTextureCacheRelease(__attribute__((cf_consumed)) CVOpenGLTextureCacheRef _Nullable textureCache) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Makes a cache for an OpenGL context.
__attribute__((visibility("default"))) extern CVReturn CVOpenGLTextureCacheCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable cacheAttributes, CGLContextObj _Nonnull cglContext, CGLPixelFormatObj _Nonnull cglPixelFormat, CFDictionaryRef _Nullable textureAttributes, __attribute__((cf_returns_retained)) CVOpenGLTextureCacheRef _Nullable * _Nonnull cacheOut) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Makes a texture with a picture, whose pixels must not be in planes.
__attribute__((visibility("default"))) extern CVReturn CVOpenGLTextureCacheCreateTextureFromImage(CFAllocatorRef _Nullable allocator, CVOpenGLTextureCacheRef _Nonnull textureCache, CVImageBufferRef _Nonnull sourceImage, CFDictionaryRef _Nullable attributes, __attribute__((cf_returns_retained)) CVOpenGLTextureRef _Nullable * _Nonnull textureOut) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Forgets the textures that are no longer used.
__attribute__((visibility("default"))) extern void CVOpenGLTextureCacheFlush(CVOpenGLTextureCacheRef _Nonnull textureCache, CVOptionFlags options) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
