#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVPixelBuffer.h>
#include <IOSurface/IOSurfaceRef.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Whether the surface can be an OpenGL texture.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferIOSurfaceOpenGLTextureCompatibilityKey API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(visionos, ios, tvos, watchos);
/// Whether OpenGL can draw into the surface.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferIOSurfaceOpenGLFBOCompatibilityKey API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(visionos, ios, tvos, watchos);
/// Whether the surface can be the contents of a layer.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferIOSurfaceCoreAnimationCompatibilityKey API_AVAILABLE(macos(10.6));
/// Whether the surface can be an OpenGL ES texture.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferIOSurfaceOpenGLESTextureCompatibilityKey API_AVAILABLE(ios(5.0), tvos(9.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, watchos);
/// Whether OpenGL ES can draw into the surface.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferIOSurfaceOpenGLESFBOCompatibilityKey API_AVAILABLE(ios(5.0), tvos(9.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, watchos);
/// The surface the pixels are in, which the buffer owns, or NULL.
__attribute__((visibility("default"))) extern IOSurfaceRef _Nullable CVPixelBufferGetIOSurface(CVPixelBufferRef _Nullable pixelBuffer) API_AVAILABLE(macos(10.6), ios(4.0), tvos(9.0), watchos(4.0));
/// Makes a buffer with the pixels of a surface.
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferCreateWithIOSurface(CFAllocatorRef _Nullable allocator, IOSurfaceRef _Nonnull surface, CFDictionaryRef _Nullable pixelBufferAttributes, CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.6));

#ifdef __cplusplus
}
#endif
