#pragma once
#include <CoreGraphics/CGBase.h>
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
    kCGImageAlphaOnly CF_SWIFT_NAME(alphaOnly) = 7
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
    kCGBitmapAlphaInfoMask CF_REFINED_FOR_SWIFT = 0x1f,
    kCGBitmapComponentInfoMask CF_REFINED_FOR_SWIFT = 0xf00,
    kCGBitmapByteOrderInfoMask CF_REFINED_FOR_SWIFT = 0x7000,
    kCGBitmapPixelFormatInfoMask CF_REFINED_FOR_SWIFT = 0xf0000,
    kCGBitmapFloatInfoMask CF_SWIFT_UNAVAILABLE("Core Graphics' Swift module has it") = kCGBitmapComponentInfoMask,
    kCGBitmapByteOrderMask CF_SWIFT_UNAVAILABLE("Core Graphics' Swift module has it") = kCGBitmapByteOrderInfoMask,
    kCGBitmapFloatComponents = kCGImageComponentFloat,
    kCGBitmapByteOrderDefault = kCGImageByteOrderDefault,
    kCGBitmapByteOrder16Little = kCGImageByteOrder16Little,
    kCGBitmapByteOrder32Little = kCGImageByteOrder32Little,
    kCGBitmapByteOrder16Big = kCGImageByteOrder16Big,
    kCGBitmapByteOrder32Big = kCGImageByteOrder32Big
};
static const CGBitmapInfo kCGBitmapByteOrder16Host = (CGBitmapInfo)kCGImageByteOrder16Host;
static const CGBitmapInfo kCGBitmapByteOrder32Host = (CGBitmapInfo)kCGImageByteOrder32Host;

CF_IMPLICIT_BRIDGING_ENABLED

/// The Core Foundation type identity of an image.
CG_EXTERN CFTypeID CGImageGetTypeID(void)
    CF_SWIFT_NAME(getter:CGImage.typeID()) API_AVAILABLE(macos(10.2), ios(2.0));

/// Retains an image.
CG_EXTERN CGImageRef _Nullable CGImageRetain(CGImageRef _Nullable image)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases an image.
CG_EXTERN void CGImageRelease(CGImageRef _Nullable image)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image width in pixels.
CG_EXTERN size_t CGImageGetWidth(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.width(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image height in pixels.
CG_EXTERN size_t CGImageGetHeight(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.height(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the bits in one image component.
CG_EXTERN size_t CGImageGetBitsPerComponent(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.bitsPerComponent(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the bits in one image pixel.
CG_EXTERN size_t CGImageGetBitsPerPixel(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.bitsPerPixel(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image row stride.
CG_EXTERN size_t CGImageGetBytesPerRow(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.bytesPerRow(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image color space.
CG_EXTERN CGColorSpaceRef _Nullable CGImageGetColorSpace(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.colorSpace(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the layout of the image's alpha component.
CG_EXTERN CGImageAlphaInfo CGImageGetAlphaInfo(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.alphaInfo(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the image channel and byte order information.
CG_EXTERN CGBitmapInfo CGImageGetBitmapInfo(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.bitmapInfo(self:)) API_AVAILABLE(macos(10.4), ios(2.0));


/// Creates an image with the supplied source pixel data.
CG_EXTERN CGImageRef _Nullable CGImageCreate(size_t width, size_t height, size_t bitsPerComponent,
    size_t bitsPerPixel, size_t bytesPerRow, CGColorSpaceRef _Nonnull space, CGBitmapInfo bitmapInfo,
    CGDataProviderRef _Nonnull provider, const CGFloat * _Nullable decode, bool shouldInterpolate,
    CGColorRenderingIntent intent)
    CF_SWIFT_NAME(CGImage.init(width:height:bitsPerComponent:bitsPerPixel:bytesPerRow:space:bitmapInfo:provider:decode:shouldInterpolate:intent:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates an image mask containing inverse-alpha samples.
CG_EXTERN CGImageRef _Nullable CGImageMaskCreate(size_t width, size_t height, size_t bitsPerComponent,
    size_t bitsPerPixel, size_t bytesPerRow, CGDataProviderRef _Nonnull provider,
    const CGFloat * _Nullable decode, bool shouldInterpolate)
    CF_SWIFT_NAME(CGImage.init(maskWidth:height:bitsPerComponent:bitsPerPixel:bytesPerRow:provider:decode:shouldInterpolate:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Makes a copy of the image.
CG_EXTERN CGImageRef _Nullable CGImageCreateCopy(CGImageRef _Nullable image)
    CF_SWIFT_NAME(CGImage.copy(self:)) API_AVAILABLE(macos(10.4), ios(2.0));

/// Creates an image from a JPEG stream.
CG_EXTERN CGImageRef _Nullable CGImageCreateWithJPEGDataProvider(CGDataProviderRef _Nonnull source,
    const CGFloat * _Nullable decode, bool shouldInterpolate, CGColorRenderingIntent intent)
    CF_SWIFT_NAME(CGImage.init(jpegDataProviderSource:decode:shouldInterpolate:intent:)) API_AVAILABLE(macos(10.1), ios(2.0));

/// Creates an image from a PNG stream.
CG_EXTERN CGImageRef _Nullable CGImageCreateWithPNGDataProvider(CGDataProviderRef _Nonnull source,
    const CGFloat * _Nullable decode, bool shouldInterpolate, CGColorRenderingIntent intent)
    CF_SWIFT_NAME(CGImage.init(pngDataProviderSource:decode:shouldInterpolate:intent:)) API_AVAILABLE(macos(10.2), ios(2.0));

/// Extracts an integral pixel region from an image.
CG_EXTERN CGImageRef _Nullable CGImageCreateWithImageInRect(CGImageRef _Nullable image, CGRect rect)
    CF_SWIFT_NAME(CGImage.cropping(self:to:)) API_AVAILABLE(macos(10.4), ios(2.0));

/// Applies the coverage of another image or image mask.
CG_EXTERN CGImageRef _Nullable CGImageCreateWithMask(CGImageRef _Nullable image, CGImageRef _Nonnull mask)
    CF_SWIFT_NAME(CGImage.masking(self:_:)) API_AVAILABLE(macos(10.4), ios(2.0));

/// Makes samples in the specified component ranges transparent.
CG_EXTERN CGImageRef _Nullable CGImageCreateWithMaskingColors(CGImageRef _Nullable image,
    const CGFloat * _Nullable components)
    CF_SWIFT_NAME(CGImage.__copy(self:maskingColorComponents:)) API_AVAILABLE(macos(10.4), ios(2.0));

/// Changes the color-space interpretation of an image's pixels.
CG_EXTERN CGImageRef _Nullable CGImageCreateCopyWithColorSpace(CGImageRef _Nullable image,
    CGColorSpaceRef _Nonnull space)
    CF_SWIFT_NAME(CGImage.copy(self:colorSpace:)) API_AVAILABLE(macos(10.3), ios(2.0));

/// Whether the image is an inverse-alpha mask.
CG_EXTERN bool CGImageIsMask(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.isMask(self:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Returns the source provider held by the image.
CG_EXTERN CGDataProviderRef _Nullable CGImageGetDataProvider(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.dataProvider(self:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Returns the stored sample-decoding range pairs.
CG_EXTERN const CGFloat * _Nullable CGImageGetDecode(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.decode(self:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Returns the interpolation preference.
CG_EXTERN bool CGImageGetShouldInterpolate(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.shouldInterpolate(self:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Returns the rendering intent.
CG_EXTERN CGColorRenderingIntent CGImageGetRenderingIntent(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.renderingIntent(self:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Returns the byte-order flags.
CG_EXTERN CGImageByteOrderInfo CGImageGetByteOrderInfo(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.byteOrderInfo(self:)) API_AVAILABLE(macos(10.14), ios(12.0));

/// Returns the packed-pixel format flags.
CG_EXTERN CGImagePixelFormatInfo CGImageGetPixelFormatInfo(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.pixelFormatInfo(self:)) API_AVAILABLE(macos(10.14), ios(12.0));

/// Returns the encoded source's type identifier, when known.
CG_EXTERN CFStringRef _Nullable CGImageGetUTType(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.utType(self:)) API_AVAILABLE(macos(10.11), ios(9.0));

/// Creates an image with specified peak brightness relative to SDR reference white.
CG_EXTERN CGImageRef _Nullable CGImageCreateWithContentHeadroom(float headroom, size_t width,
    size_t height, size_t bitsPerComponent, size_t bitsPerPixel, size_t bytesPerRow,
    CGColorSpaceRef _Nonnull space, CGBitmapInfo bitmapInfo, CGDataProviderRef _Nonnull provider,
    const CGFloat * _Nullable decode, bool shouldInterpolate, CGColorRenderingIntent intent)
    CF_SWIFT_NAME(CGImage.init(headroom:width:height:bitsPerComponent:bitsPerPixel:bytesPerRow:space:bitmapInfo:provider:decode:shouldInterpolate:intent:)) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Copies an image with updated peak-brightness metadata.
CG_EXTERN CGImageRef _Nullable CGImageCreateCopyWithContentHeadroom(float headroom, CGImageRef _Nonnull image)
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Default peak-brightness headroom for HDR images.
CG_EXTERN float kCGDefaultHDRImageContentHeadroom API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Returns the recorded peak-brightness headroom.
CG_EXTERN float CGImageGetContentHeadroom(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.contentHeadroom(self:)) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Whether the image's recorded luminance calls for tone mapping.
CG_EXTERN bool CGImageShouldToneMap(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.shouldToneMap(self:)) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Whether the source carries image-specific tone mapping metadata.
CG_EXTERN bool CGImageContainsImageSpecificToneMappingMetadata(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.containsImageSpecificToneMappingMetadata(self:)) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Estimates peak brightness from image samples.
CG_EXTERN float CGImageCalculateContentHeadroom(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.calculatedContentHeadroom(self:)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));

/// Returns the recorded average brightness.
CG_EXTERN float CGImageGetContentAverageLightLevel(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.contentAverageLightLevel(self:)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));

/// Estimates average brightness from image samples.
CG_EXTERN float CGImageCalculateContentAverageLightLevel(CGImageRef _Nullable image)
    CF_SWIFT_NAME(getter:CGImage.calculatedContentAverageLightLevel(self:)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));

/// Copies an image with updated average brightness.
CG_EXTERN CGImageRef _Nullable CGImageCreateCopyWithContentAverageLightLevel(CGImageRef _Nullable image, float avll)
    CF_SWIFT_NAME(CGImage.copy(self:contentAverageLightLevel:)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));

/// Copies the image with estimated peak and average brightness metadata.
CG_EXTERN CGImageRef _Nullable CGImageCreateCopyWithCalculatedHDRStats(CGImageRef _Nullable image)
    CF_SWIFT_NAME(CGImage.copyWithCalculatedHDRStats(self:)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));

CF_IMPLICIT_BRIDGING_DISABLED
