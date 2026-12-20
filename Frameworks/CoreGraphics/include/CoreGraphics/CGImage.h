#pragma once
#include <CoreGraphics/CGColorSpace.h>
#include <stddef.h>

/// An immutable image.
typedef struct CF_BRIDGED_TYPE(id) CGImage *CGImageRef;

/// Indicates whether and where a bitmap stores its alpha component.
typedef CF_ENUM(uint32_t, CGImageAlphaInfo) {
    kCGImageAlphaNone = 0,
    kCGImageAlphaPremultipliedLast = 1,
    kCGImageAlphaPremultipliedFirst = 2,
    kCGImageAlphaLast = 3,
    kCGImageAlphaFirst = 4,
    kCGImageAlphaNoneSkipLast = 5,
    kCGImageAlphaNoneSkipFirst = 6,
    kCGImageAlphaOnly = 7
};
/// Encodes component and byte ordering of the bitmap.
typedef uint32_t CGBitmapInfo;
enum {
    kCGBitmapAlphaInfoMask = 31,
    kCGBitmapFloatInfoMask = 0xF00,
    kCGBitmapFloatComponents = 0x100,
    kCGBitmapByteOrderMask = 0x7000,
    kCGBitmapByteOrderDefault = 0,
    kCGBitmapByteOrder16Little = 0x1000,
    kCGBitmapByteOrder32Little = 0x2000,
    kCGBitmapByteOrder16Big = 0x3000,
    kCGBitmapByteOrder32Big = 0x4000
};

/// The Core Foundation type identity of an image.
extern CFTypeID CGImageGetTypeID(void) API_AVAILABLE(macos(10.2), ios(2.0));

/// Retains an image.
extern CGImageRef CGImageRetain(CGImageRef image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases an image.
extern void CGImageRelease(CGImageRef image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image width in pixels.
extern size_t CGImageGetWidth(CGImageRef image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image height in pixels.
extern size_t CGImageGetHeight(CGImageRef image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the bits in one image component.
extern size_t CGImageGetBitsPerComponent(CGImageRef image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the bits in one image pixel.
extern size_t CGImageGetBitsPerPixel(CGImageRef image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image row stride.
extern size_t CGImageGetBytesPerRow(CGImageRef image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image color space.
extern CGColorSpaceRef CGImageGetColorSpace(CGImageRef image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the layout of the image's alpha component.
extern CGImageAlphaInfo CGImageGetAlphaInfo(CGImageRef image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image channel and byte order information.
extern CGBitmapInfo CGImageGetBitmapInfo(CGImageRef image) API_AVAILABLE(macos(10.4), ios(2.0));
