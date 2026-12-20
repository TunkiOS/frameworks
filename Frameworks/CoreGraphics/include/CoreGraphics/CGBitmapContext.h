#pragma once
#include <CoreGraphics/CGContext.h>
#include <CoreGraphics/CGImage.h>
#include <stddef.h>

/// Releases a context's caller-supplied memory.
typedef void (*CGBitmapContextReleaseDataCallback)(void *releaseInfo, void *data);
/// Creates a bitmap drawing destination.
extern CGContextRef CGBitmapContextCreate(void *data, size_t width, size_t height, size_t bitsPerComponent,
                                          size_t bytesPerRow, CGColorSpaceRef space, CGBitmapInfo bitmapInfo) API_AVAILABLE(macos(10.0), ios(2.0));
/// Creates a bitmap drawing destination with a memory release callback.
extern CGContextRef CGBitmapContextCreateWithData(void *data, size_t width, size_t height, size_t bitsPerComponent,
                                                  size_t bytesPerRow, CGColorSpaceRef space, CGBitmapInfo bitmapInfo,
                                                  CGBitmapContextReleaseDataCallback releaseCallback, void *releaseInfo) API_AVAILABLE(macos(10.6), ios(4.0));
/// Returns the bitmap's drawing memory.
extern void *CGBitmapContextGetData(CGContextRef context) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns its width in pixels.
extern size_t CGBitmapContextGetWidth(CGContextRef context) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns its height in pixels.
extern size_t CGBitmapContextGetHeight(CGContextRef context) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the number of bits in one component.
extern size_t CGBitmapContextGetBitsPerComponent(CGContextRef context) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the number of bits in a pixel.
extern size_t CGBitmapContextGetBitsPerPixel(CGContextRef context) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the bitmap's row stride.
extern size_t CGBitmapContextGetBytesPerRow(CGContextRef context) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the associated color space.
extern CGColorSpaceRef CGBitmapContextGetColorSpace(CGContextRef context) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the alpha layout.
extern CGImageAlphaInfo CGBitmapContextGetAlphaInfo(CGContextRef context) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the component and byte-order information.
extern CGBitmapInfo CGBitmapContextGetBitmapInfo(CGContextRef context) API_AVAILABLE(macos(10.4), ios(2.0));
/// Creates an immutable snapshot of the bitmap pixels.
extern CGImageRef CGBitmapContextCreateImage(CGContextRef context) API_AVAILABLE(macos(10.4), ios(2.0));
