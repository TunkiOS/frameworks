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
/// Describes whether components are stored as integer or floating-point values.
typedef CF_ENUM(uint32_t, CGImageComponentInfo) {
    kCGImageComponentInteger = 0,
    kCGImageComponentFloat = 0x100
};

/// Byte order of the image's storage words.
typedef CF_ENUM(uint32_t, CGImageByteOrderInfo) {
    kCGImageByteOrderMask = 0x7000,
    kCGImageByteOrderDefault = 0,
    kCGImageByteOrder16Little = 0x1000,
    kCGImageByteOrder32Little = 0x2000,
    kCGImageByteOrder16Big = 0x3000,
    kCGImageByteOrder32Big = 0x4000,
#if __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
    kCGImageByteOrder16Host = kCGImageByteOrder16Big,
    kCGImageByteOrder32Host = kCGImageByteOrder32Big
#else
    kCGImageByteOrder16Host = kCGImageByteOrder16Little,
    kCGImageByteOrder32Host = kCGImageByteOrder32Little
#endif
};

/// Selects the organization of components within a pixel.
typedef CF_ENUM(uint32_t, CGImagePixelFormatInfo) {
    kCGImagePixelFormatMask = 0xf0000,
    kCGImagePixelFormatPacked = 0,
    kCGImagePixelFormatRGB555 = 0x10000,
    kCGImagePixelFormatRGB565 = 0x20000,
    kCGImagePixelFormatRGB101010 = 0x30000,
    kCGImagePixelFormatRGBCIF10 = 0x40000
};

/// Encodes component and byte ordering of the bitmap.
typedef CF_OPTIONS(uint32_t, CGBitmapInfo) {
    kCGBitmapAlphaInfoMask = 0x1f,
    kCGBitmapComponentInfoMask = 0xf00,
    kCGBitmapByteOrderInfoMask = 0x7000,
    kCGBitmapPixelFormatInfoMask = 0xf0000,
    kCGBitmapFloatInfoMask = kCGBitmapComponentInfoMask,
    kCGBitmapByteOrderMask = kCGBitmapByteOrderInfoMask,
    kCGBitmapFloatComponents = kCGImageComponentFloat,
    kCGBitmapByteOrderDefault = kCGImageByteOrderDefault,
    kCGBitmapByteOrder16Little = kCGImageByteOrder16Little,
    kCGBitmapByteOrder32Little = kCGImageByteOrder32Little,
    kCGBitmapByteOrder16Big = kCGImageByteOrder16Big,
    kCGBitmapByteOrder32Big = kCGImageByteOrder32Big
};
static const CGBitmapInfo kCGBitmapByteOrder16Host = (CGBitmapInfo)kCGImageByteOrder16Host;
static const CGBitmapInfo kCGBitmapByteOrder32Host = (CGBitmapInfo)kCGImageByteOrder32Host;

/// The Core Foundation type identity of an image.
extern CFTypeID CGImageGetTypeID(void) API_AVAILABLE(macos(10.2), ios(2.0));

/// Retains an image.
extern CGImageRef _Nullable CGImageRetain(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases an image.
extern void CGImageRelease(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image width in pixels.
extern size_t CGImageGetWidth(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image height in pixels.
extern size_t CGImageGetHeight(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the bits in one image component.
extern size_t CGImageGetBitsPerComponent(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the bits in one image pixel.
extern size_t CGImageGetBitsPerPixel(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image row stride.
extern size_t CGImageGetBytesPerRow(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image color space.
extern CGColorSpaceRef _Nullable CGImageGetColorSpace(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the layout of the image's alpha component.
extern CGImageAlphaInfo CGImageGetAlphaInfo(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image channel and byte order information.
extern CGBitmapInfo CGImageGetBitmapInfo(CGImageRef _Nullable image) API_AVAILABLE(macos(10.4), ios(2.0));


/// Creates an image with the supplied source pixel data.
extern CGImageRef _Nullable CGImageCreate(size_t width, size_t height, size_t bitsPerComponent,
    size_t bitsPerPixel, size_t bytesPerRow, CGColorSpaceRef _Nullable space, CGBitmapInfo bitmapInfo,
    CGDataProviderRef _Nullable provider, const CGFloat * _Nullable decode, bool shouldInterpolate,
    CGColorRenderingIntent intent) API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates an image mask containing inverse-alpha samples.
extern CGImageRef _Nullable CGImageMaskCreate(size_t width, size_t height, size_t bitsPerComponent,
    size_t bitsPerPixel, size_t bytesPerRow, CGDataProviderRef _Nullable provider,
    const CGFloat * _Nullable decode, bool shouldInterpolate) API_AVAILABLE(macos(10.0), ios(2.0));

/// Makes a copy of the image.
extern CGImageRef _Nullable CGImageCreateCopy(CGImageRef _Nullable image) API_AVAILABLE(macos(10.4), ios(2.0));

/// Creates an image from a JPEG stream.
extern CGImageRef _Nullable CGImageCreateWithJPEGDataProvider(CGDataProviderRef _Nullable source,
    const CGFloat * _Nullable decode, bool shouldInterpolate, CGColorRenderingIntent intent)
    API_AVAILABLE(macos(10.1), ios(2.0));

/// Creates an image from a PNG stream.
extern CGImageRef _Nullable CGImageCreateWithPNGDataProvider(CGDataProviderRef _Nullable source,
    const CGFloat * _Nullable decode, bool shouldInterpolate, CGColorRenderingIntent intent)
    API_AVAILABLE(macos(10.2), ios(2.0));

/// Extracts an integral pixel region from an image.
extern CGImageRef _Nullable CGImageCreateWithImageInRect(CGImageRef _Nullable image, CGRect rect)
    API_AVAILABLE(macos(10.4), ios(2.0));

/// Applies the coverage of another image or image mask.
extern CGImageRef _Nullable CGImageCreateWithMask(CGImageRef _Nullable image, CGImageRef _Nullable mask)
    API_AVAILABLE(macos(10.4), ios(2.0));

/// Makes samples in the specified component ranges transparent.
extern CGImageRef _Nullable CGImageCreateWithMaskingColors(CGImageRef _Nullable image,
    const CGFloat * _Nullable components) API_AVAILABLE(macos(10.4), ios(2.0));

/// Changes the color-space interpretation of an image's pixels.
extern CGImageRef _Nullable CGImageCreateCopyWithColorSpace(CGImageRef _Nullable image,
    CGColorSpaceRef _Nullable space) API_AVAILABLE(macos(10.3), ios(2.0));

/// Whether the image is an inverse-alpha mask.
extern bool CGImageIsMask(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));

/// Returns the source provider held by the image.
extern CGDataProviderRef _Nullable CGImageGetDataProvider(CGImageRef _Nullable image)
    API_AVAILABLE(macos(10.0), ios(2.0));

/// Returns the stored sample-decoding range pairs.
extern const CGFloat * _Nullable CGImageGetDecode(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));

/// Returns the interpolation preference.
extern bool CGImageGetShouldInterpolate(CGImageRef _Nullable image) API_AVAILABLE(macos(10.0), ios(2.0));

/// Returns the rendering intent.
extern CGColorRenderingIntent CGImageGetRenderingIntent(CGImageRef _Nullable image)
    API_AVAILABLE(macos(10.0), ios(2.0));

/// Returns the byte-order flags.
extern CGImageByteOrderInfo CGImageGetByteOrderInfo(CGImageRef _Nullable image) API_AVAILABLE(macos(10.14), ios(12.0));

/// Returns the packed-pixel format flags.
extern CGImagePixelFormatInfo CGImageGetPixelFormatInfo(CGImageRef _Nullable image) API_AVAILABLE(macos(10.14), ios(12.0));

/// Returns the encoded source's type identifier, when known.
extern CFStringRef _Nullable CGImageGetUTType(CGImageRef _Nullable image) API_AVAILABLE(macos(10.11), ios(9.0));

/// Creates an image with specified peak brightness relative to SDR reference white.
extern CGImageRef _Nullable CGImageCreateWithContentHeadroom(float headroom, size_t width,
    size_t height, size_t bitsPerComponent, size_t bitsPerPixel, size_t bytesPerRow,
    CGColorSpaceRef _Nullable space, CGBitmapInfo bitmapInfo, CGDataProviderRef _Nullable provider,
    const CGFloat * _Nullable decode, bool shouldInterpolate, CGColorRenderingIntent intent)
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Copies an image with updated peak-brightness metadata.
extern CGImageRef _Nullable CGImageCreateCopyWithContentHeadroom(float headroom, CGImageRef _Nullable image)
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Default peak-brightness headroom for HDR images.
extern float kCGDefaultHDRImageContentHeadroom API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Returns the recorded peak-brightness headroom.
extern float CGImageGetContentHeadroom(CGImageRef _Nullable image)
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Whether the image's recorded luminance calls for tone mapping.
extern bool CGImageShouldToneMap(CGImageRef _Nullable image)
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Whether the source carries image-specific tone mapping metadata.
extern bool CGImageContainsImageSpecificToneMappingMetadata(CGImageRef _Nullable image)
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Estimates peak brightness from image samples.
extern float CGImageCalculateContentHeadroom(CGImageRef _Nullable image)
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));

/// Returns the recorded average brightness.
extern float CGImageGetContentAverageLightLevel(CGImageRef _Nullable image)
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));

/// Estimates average brightness from image samples.
extern float CGImageCalculateContentAverageLightLevel(CGImageRef _Nullable image)
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));

/// Copies an image with updated average brightness.
extern CGImageRef _Nullable CGImageCreateCopyWithContentAverageLightLevel(CGImageRef _Nullable image, float avll)
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));

/// Copies the image with estimated peak and average brightness metadata.
extern CGImageRef _Nullable CGImageCreateCopyWithCalculatedHDRStats(CGImageRef _Nullable image)
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
