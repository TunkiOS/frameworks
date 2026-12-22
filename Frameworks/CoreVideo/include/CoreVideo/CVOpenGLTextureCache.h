#pragma once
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
typedef struct __CVOpenGLTextureCache *CVOpenGLTextureCacheRef;
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLTextureCacheChromaSamplingModeKey API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLTextureCacheChromaSamplingModeAutomatic API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLTextureCacheChromaSamplingModeHighestQuality API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLTextureCacheChromaSamplingModeBestPerformance API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern CFTypeID CVOpenGLTextureCacheGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern CVOpenGLTextureCacheRef _Nullable CVOpenGLTextureCacheRetain(CVOpenGLTextureCacheRef _Nullable textureCache) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern void CVOpenGLTextureCacheRelease(__attribute__((cf_consumed)) CVOpenGLTextureCacheRef _Nullable textureCache) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern CVReturn CVOpenGLTextureCacheCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable cacheAttributes, CGLContextObj _Nonnull cglContext, CGLPixelFormatObj _Nonnull cglPixelFormat, CFDictionaryRef _Nullable textureAttributes, __attribute__((cf_returns_retained)) CVOpenGLTextureCacheRef _Nullable * _Nonnull cacheOut) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern CVReturn CVOpenGLTextureCacheCreateTextureFromImage(CFAllocatorRef _Nullable allocator, CVOpenGLTextureCacheRef _Nonnull textureCache, CVImageBufferRef _Nonnull sourceImage, CFDictionaryRef _Nullable attributes, __attribute__((cf_returns_retained)) CVOpenGLTextureRef _Nullable * _Nonnull textureOut) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern void CVOpenGLTextureCacheFlush(CVOpenGLTextureCacheRef _Nonnull textureCache, CVOptionFlags options) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
