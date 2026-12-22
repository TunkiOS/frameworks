#pragma once
#include <os/availability.h>
#include <vImage/vImage_Types.h>
#include <CoreGraphics/CoreGraphics.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CGFloat *kvImageDecodeArray_16Q12Format;

struct vImage_CGImageFormat {
    uint32_t bitsPerComponent;
    uint32_t bitsPerPixel;
    CGColorSpaceRef colorSpace;
    CGBitmapInfo bitmapInfo;
    uint32_t version;
    const CGFloat *decode;
    CGColorRenderingIntent renderingIntent;
};
typedef struct vImage_CGImageFormat vImage_CGImageFormat;
__attribute__((visibility("default"))) vImage_Error vImageBuffer_Init(vImage_Buffer *buf, vImagePixelCount height, vImagePixelCount width, uint32_t pixelBits, vImage_Flags flags) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) CGSize vImageBuffer_GetSize(const vImage_Buffer *buf) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) uint32_t vImageCGImageFormat_GetComponentCount(const vImage_CGImageFormat *format) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) Boolean vImageCGImageFormat_IsEqual(const vImage_CGImageFormat *f1, const vImage_CGImageFormat *f2) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageBuffer_InitWithCGImage(vImage_Buffer *buf, vImage_CGImageFormat *format, const CGFloat *backgroundColor, CGImageRef image, vImage_Flags flags) __attribute__((nonnull(1, 2, 4))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) CGImageRef vImageCreateCGImageFromBuffer(const vImage_Buffer *buf, const vImage_CGImageFormat *format, void (*callback)(void *, void *), void *userData, vImage_Flags flags, vImage_Error *error) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) void vImageConverter_Retain(vImageConverterRef converter) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) void vImageConverter_Release(vImageConverterRef converter) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImageConverterRef vImageConverter_CreateWithCGImageFormat(const vImage_CGImageFormat *srcFormat, const vImage_CGImageFormat *destFormat, const CGFloat *backgroundColor, vImage_Flags flags, vImage_Error *error) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImageConverterRef vImageConverter_CreateWithColorSyncCodeFragment(CFTypeRef codeFragment, const vImage_CGImageFormat *srcFormat, const vImage_CGImageFormat *destFormat, const CGFloat *backgroundColor, vImage_Flags flags, vImage_Error *error) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImageConverterRef vImageConverter_CreateWithCGColorConversionInfo(CGColorConversionInfoRef colorConversionInfoRef, const vImage_CGImageFormat *sFormat, const vImage_CGImageFormat *dFormat, const CGFloat *bg, vImage_Flags flags, vImage_Error *error) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0));
__attribute__((visibility("default"))) vImage_Error vImageConverter_MustOperateOutOfPlace(const vImageConverterRef converter, const vImage_Buffer *srcs, const vImage_Buffer *dests, vImage_Flags flags) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) unsigned long vImageConverter_GetNumberOfSourceBuffers(const vImageConverterRef converter) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) unsigned long vImageConverter_GetNumberOfDestinationBuffers(const vImageConverterRef converter) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
typedef uint32_t vImageBufferTypeCode;

enum {
    kvImageBufferTypeCode_EndOfList API_AVAILABLE(macos(10.9)) = 0,
    kvImageBufferTypeCode_ColorSpaceChannel1 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel2 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel3 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel4 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel5 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel6 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel7 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel8 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel9 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel10 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel11 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel12 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel13 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel14 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel15 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_ColorSpaceChannel16 API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_Alpha API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_Indexed API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_CVPixelBuffer_YCbCr API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_Luminance API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_Chroma API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_Cb API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_Cr API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_CGFormat API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_Chunky API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_UniqueFormatCount API_AVAILABLE(macos(10.9)),
    kvImageBufferTypeCode_Monochrome API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel1,
    kvImageBufferTypeCode_RGB_Red API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel1,
    kvImageBufferTypeCode_RGB_Green API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel2,
    kvImageBufferTypeCode_RGB_Blue API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel3,
    kvImageBufferTypeCode_CMYK_Cyan API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel1,
    kvImageBufferTypeCode_CMYK_Magenta API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel2,
    kvImageBufferTypeCode_CMYK_Yellow API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel3,
    kvImageBufferTypeCode_CMYK_Black API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel4,
    kvImageBufferTypeCode_XYZ_X API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel1,
    kvImageBufferTypeCode_XYZ_Y API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel2,
    kvImageBufferTypeCode_XYZ_Z API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel3,
    kvImageBufferTypeCode_LAB_L API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel1,
    kvImageBufferTypeCode_LAB_A API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel2,
    kvImageBufferTypeCode_LAB_B API_AVAILABLE(macos(10.9)) = kvImageBufferTypeCode_ColorSpaceChannel3
};
__attribute__((visibility("default"))) const vImageBufferTypeCode *vImageConverter_GetSourceBufferOrder(vImageConverterRef converter) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) const vImageBufferTypeCode *vImageConverter_GetDestinationBufferOrder(vImageConverterRef converter) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImage_Error vImageConvert_AnyToAny(const vImageConverterRef converter, const vImage_Buffer *srcs, const vImage_Buffer *dests, void *tempBuffer, vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));

#ifdef __cplusplus
}
#endif
