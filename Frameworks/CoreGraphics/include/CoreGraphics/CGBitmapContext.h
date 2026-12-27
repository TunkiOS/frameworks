#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGContext.h>
#include <CoreGraphics/CGImage.h>
#include <CoreGraphics/CGRenderingBufferProvider.h>
#include <CoreFoundation/CFByteOrder.h>
#include <CoreFoundation/CFError.h>
#include <stddef.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// Releases a context's caller-supplied memory.
typedef void (*CGBitmapContextReleaseDataCallback)(void * _Nullable releaseInfo, void * _Nullable data);
/// Creates a bitmap drawing destination.
CG_EXTERN CGContextRef _Nullable CGBitmapContextCreate(void * _Nullable data, size_t width, size_t height, size_t bitsPerComponent,
                                          size_t bytesPerRow, CGColorSpaceRef _Nullable space, CGBitmapInfo bitmapInfo)
    CF_SWIFT_NAME(CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Creates a bitmap drawing destination with a memory release callback.
CG_EXTERN CGContextRef _Nullable CGBitmapContextCreateWithData(void * _Nullable data, size_t width, size_t height, size_t bitsPerComponent,
                                                  size_t bytesPerRow, CGColorSpaceRef _Nullable space, CGBitmapInfo bitmapInfo,
                                                  CGBitmapContextReleaseDataCallback _Nullable releaseCallback, void * _Nullable releaseInfo)
    CF_SWIFT_NAME(CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:releaseCallback:releaseInfo:)) API_AVAILABLE(macos(10.6), ios(4.0));
#ifdef __swift__
/// The same two functions for Swift programs that give the bitmap's layout as a plain number.
CG_EXTERN CGContextRef _Nullable __CGBitmapContextCreate(void * _Nullable data, size_t width, size_t height, size_t bitsPerComponent,
                                          size_t bytesPerRow, CGColorSpaceRef _Nonnull space, uint32_t bitmapInfo) __asm__("_CGBitmapContextCreate")
    CF_SWIFT_NAME(CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:)) API_AVAILABLE(macos(10.0), ios(2.0));
CG_EXTERN CGContextRef _Nullable __CGBitmapContextCreateWithData(void * _Nullable data, size_t width, size_t height, size_t bitsPerComponent,
                                                  size_t bytesPerRow, CGColorSpaceRef _Nonnull space, uint32_t bitmapInfo,
                                                  CGBitmapContextReleaseDataCallback _Nullable releaseCallback, void * _Nullable releaseInfo) __asm__("_CGBitmapContextCreateWithData")
    CF_SWIFT_NAME(CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:releaseCallback:releaseInfo:)) API_AVAILABLE(macos(10.6), ios(4.0));
#endif
/// Returns the bitmap's drawing memory.
CG_EXTERN void * _Nullable CGBitmapContextGetData(CGContextRef _Nullable context)
    CF_SWIFT_NAME(getter:CGContext.data(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns its width in pixels.
CG_EXTERN size_t CGBitmapContextGetWidth(CGContextRef _Nullable context)
    CF_SWIFT_NAME(getter:CGContext.width(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns its height in pixels.
CG_EXTERN size_t CGBitmapContextGetHeight(CGContextRef _Nullable context)
    CF_SWIFT_NAME(getter:CGContext.height(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the number of bits in one component.
CG_EXTERN size_t CGBitmapContextGetBitsPerComponent(CGContextRef _Nullable context)
    CF_SWIFT_NAME(getter:CGContext.bitsPerComponent(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the number of bits in a pixel.
CG_EXTERN size_t CGBitmapContextGetBitsPerPixel(CGContextRef _Nullable context)
    CF_SWIFT_NAME(getter:CGContext.bitsPerPixel(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the bitmap's row stride.
CG_EXTERN size_t CGBitmapContextGetBytesPerRow(CGContextRef _Nullable context)
    CF_SWIFT_NAME(getter:CGContext.bytesPerRow(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the associated color space.
CG_EXTERN CGColorSpaceRef _Nullable CGBitmapContextGetColorSpace(CGContextRef _Nullable context)
    CF_SWIFT_NAME(getter:CGContext.colorSpace(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the alpha layout.
CG_EXTERN CGImageAlphaInfo CGBitmapContextGetAlphaInfo(CGContextRef _Nullable context)
    CF_SWIFT_NAME(getter:CGContext.alphaInfo(self:)) API_AVAILABLE(macos(10.2), ios(2.0));
/// Returns the component and byte-order information.
CG_EXTERN CGBitmapInfo CGBitmapContextGetBitmapInfo(CGContextRef _Nullable context)
    CF_SWIFT_NAME(getter:CGContext.bitmapInfo(self:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Creates an immutable snapshot of the bitmap pixels.
CG_EXTERN CGImageRef _Nullable CGBitmapContextCreateImage(CGContextRef _Nullable context)
    CF_SWIFT_NAME(CGContext.makeImage(self:)) API_AVAILABLE(macos(10.4), ios(2.0));

// Contexts that choose their pixels by what is drawn. This framework does not have them yet.

/// The color models that content uses.
typedef CF_OPTIONS(uint32_t, CGColorModel) {
    kCGColorModelNoColorant = 0,
    kCGColorModelGray = 1 << 0,
    kCGColorModelRGB CF_SWIFT_NAME(rgb) = 1 << 1,
    kCGColorModelCMYK CF_SWIFT_NAME(cmyk) = 1 << 2,
    kCGColorModelLab = 1 << 3,
    kCGColorModelDeviceN = 1 << 4
};

/// What one component of a pixel is stored as.
typedef CF_ENUM(uint32_t, CGComponent) {
    kCGComponentUnknown = 0,
    kCGComponentInteger8Bit = 1,
    kCGComponentInteger10Bit = 6,
    kCGComponentInteger16Bit = 2,
    kCGComponentInteger32Bit = 3,
    kCGComponentFloat16Bit = 5,
    kCGComponentFloat32Bit = 4
};

/// Which components a pixel has, in order; X is one that isn't used.
typedef CF_ENUM(uint32_t, CGBitmapLayout) {
    kCGBitmapLayoutAlphaOnly CF_SWIFT_NAME(alphaOnly) = 0,
    kCGBitmapLayoutGray CF_SWIFT_NAME(gray) = 1,
    kCGBitmapLayoutGrayAlpha CF_SWIFT_NAME(grayAlpha) = 2,
    kCGBitmapLayoutRGBA CF_SWIFT_NAME(rgba) = 3,
    kCGBitmapLayoutARGB CF_SWIFT_NAME(argb) = 4,
    kCGBitmapLayoutRGBX CF_SWIFT_NAME(rgbx) = 5,
    kCGBitmapLayoutXRGB CF_SWIFT_NAME(xrgb) = 6,
    kCGBitmapLayoutBGRA CF_SWIFT_NAME(bgra) = 7,
    kCGBitmapLayoutBGRX CF_SWIFT_NAME(bgrx) = 8,
    kCGBitmapLayoutABGR CF_SWIFT_NAME(abgr) = 9,
    kCGBitmapLayoutXBGR CF_SWIFT_NAME(xbgr) = 10,
    kCGBitmapLayoutCMYK CF_SWIFT_NAME(cmyk) = 11
};

/// What was found of the content drawn.
typedef struct {
    CGComponent deepestImageComponent;
    CGColorModel contentColorModels;
    bool hasWideGamut;
    bool hasTransparency;
    float largestContentHeadroom;
} CGContentInfo;

/// The bitmap that is about to be made for it.
typedef struct {
    const size_t width;
    const size_t height;
    size_t bytesPerPixel;
    size_t alignedBytesPerRow;
    CGComponent component;
    CGBitmapLayout layout;
    CGImagePixelFormatInfo format;
    CGColorSpaceRef _Nonnull colorSpace;
    bool hasPremultipliedAlpha;
    CFByteOrder byteOrder;
    float edrTargetHeadroom;
} CGBitmapParameters CF_REFINED_FOR_SWIFT;

/// The option for the most bits a component can have.
CG_EXTERN const CFStringRef _Nonnull kCGAdaptiveMaximumBitDepth CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0));

#if defined(__BLOCKS__)
/// Makes such a context. The blocks can change the bitmap's parameters, give
/// its memory, see it when it is done with, and hear of an error.
CG_EXTERN CGContextRef _Nullable CGBitmapContextCreateAdaptive(size_t width, size_t height, CFDictionaryRef _Nullable options,
    bool (^ _Nullable resolve)(const CGContentInfo * _Nonnull content, CGBitmapParameters * _Nonnull bitmap),
    CGRenderingBufferProviderRef _Nullable (^ _Nullable allocate)(const CGContentInfo * _Nonnull content, const CGBitmapParameters * _Nonnull bitmap),
    void (^ _Nullable release)(CGRenderingBufferProviderRef _Nonnull provider, const CGContentInfo * _Nonnull content, const CGBitmapParameters * _Nonnull bitmap),
    void (^ _Nullable failed)(CFErrorRef _Nonnull error, const CGContentInfo * _Nonnull content, const CGBitmapParameters * _Nonnull bitmap))
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0));
#endif

CF_IMPLICIT_BRIDGING_DISABLED
