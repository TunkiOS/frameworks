#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVPixelBuffer.h>
#include <IOSurface/IOSurfaceRef.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferIOSurfaceOpenGLTextureCompatibilityKey API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(visionos, ios, tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferIOSurfaceOpenGLFBOCompatibilityKey API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(visionos, ios, tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferIOSurfaceCoreAnimationCompatibilityKey API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferIOSurfaceOpenGLESTextureCompatibilityKey API_AVAILABLE(ios(5.0), tvos(9.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferIOSurfaceOpenGLESFBOCompatibilityKey API_AVAILABLE(ios(5.0), tvos(9.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, watchos);
__attribute__((visibility("default"))) extern IOSurfaceRef _Nullable CVPixelBufferGetIOSurface(CVPixelBufferRef _Nullable pixelBuffer) API_AVAILABLE(macos(10.6), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferCreateWithIOSurface(CFAllocatorRef _Nullable allocator, IOSurfaceRef _Nonnull surface, CFDictionaryRef _Nullable pixelBufferAttributes, CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.6));

#ifdef __cplusplus
}
#endif
