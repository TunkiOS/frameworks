#pragma once
#include <os/availability.h>

#define vImage_CVUtilities_h 1

#include <vImage/vImage_Utilities.h>
#include <vImage/Conversion.h>
#include <CoreVideo/CVPixelBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) vImage_Error vImageBuffer_InitWithCVPixelBuffer(vImage_Buffer *buffer, vImage_CGImageFormat *desiredFormat, CVPixelBufferRef cvPixelBuffer, vImageCVImageFormatRef cvImageFormat, const CGFloat *backgroundColor, vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImage_Error vImageBuffer_CopyToCVPixelBuffer(const vImage_Buffer *buffer, const vImage_CGImageFormat *bufferFormat, CVPixelBufferRef cvPixelBuffer, vImageCVImageFormatRef cvImageFormat, const CGFloat *backgroundColor, vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImageCVImageFormatRef vImageCVImageFormat_CreateWithCVPixelBuffer(CVPixelBufferRef buffer) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImageCVImageFormatRef vImageCVImageFormat_Create(uint32_t imageFormatType, const vImage_ARGBToYpCbCrMatrix *matrix, CFStringRef cvImageBufferChromaLocation, CGColorSpaceRef baseColorspace, int alphaIsOneHint) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImageCVImageFormatRef vImageCVImageFormat_Copy(vImageConstCVImageFormatRef format) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) void vImageCVImageFormat_Retain(vImageCVImageFormatRef fmt) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) void vImageCVImageFormat_Release(vImageCVImageFormatRef fmt) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
typedef ssize_t vImageCVImageFormatError;

enum {
    kvImageCVImageFormat_NoError API_AVAILABLE(macos(10.10)) = 0,
    kvImageCVImageFormat_ConversionMatrix API_AVAILABLE(macos(10.10)) = -21600,
    kvImageCVImageFormat_ChromaSiting API_AVAILABLE(macos(10.10)) = -21601,
    kvImageCVImageFormat_ColorSpace API_AVAILABLE(macos(10.10)) = -21602,
    kvImageCVImageFormat_VideoChannelDescription API_AVAILABLE(macos(10.10)) = -21603,
    kvImageCVImageFormat_AlphaIsOneHint API_AVAILABLE(macos(10.10)) = -21604
};

struct vImageChannelDescription {
    CGFloat min;
    CGFloat zero;
    CGFloat full;
    CGFloat max;
};
typedef struct vImageChannelDescription vImageChannelDescription;
typedef uint32_t vImageMatrixType;

enum {
    kvImageMatrixType_None API_AVAILABLE(macos(10.10)) = 0,
    kvImageMatrixType_ARGBToYpCbCrMatrix API_AVAILABLE(macos(10.10)) = 1
};
__attribute__((visibility("default"))) uint32_t vImageCVImageFormat_GetFormatCode(vImageConstCVImageFormatRef format) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) uint32_t vImageCVImageFormat_GetChannelCount(vImageConstCVImageFormatRef format) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) const vImageBufferTypeCode *vImageCVImageFormat_GetChannelNames(vImageConstCVImageFormatRef format) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) CGColorSpaceRef vImageCVImageFormat_GetColorSpace(vImageConstCVImageFormatRef format) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImage_Error vImageCVImageFormat_SetColorSpace(vImageCVImageFormatRef format, CGColorSpaceRef colorspace) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) CFStringRef vImageCVImageFormat_GetChromaSiting(vImageConstCVImageFormatRef format) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImage_Error vImageCVImageFormat_SetChromaSiting(vImageCVImageFormatRef format, CFStringRef siting) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) const void *vImageCVImageFormat_GetConversionMatrix(vImageConstCVImageFormatRef format, vImageMatrixType *outType) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImage_Error vImageCVImageFormat_CopyConversionMatrix(vImageCVImageFormatRef format, const void *matrix, vImageMatrixType inType) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) int vImageCVImageFormat_GetAlphaHint(vImageConstCVImageFormatRef format) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImage_Error vImageCVImageFormat_SetAlphaHint(vImageCVImageFormatRef format, int alphaIsOne) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) const vImageChannelDescription *vImageCVImageFormat_GetChannelDescription(vImageConstCVImageFormatRef format, vImageBufferTypeCode type) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImage_Error vImageCVImageFormat_CopyChannelDescription(vImageCVImageFormatRef format, const vImageChannelDescription *desc, vImageBufferTypeCode type) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) void *vImageCVImageFormat_GetUserData(vImageConstCVImageFormatRef format) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImage_Error vImageCVImageFormat_SetUserData(vImageCVImageFormatRef format, void *userData, void (*userDataReleaseCallback)(vImageCVImageFormatRef, void *)) __attribute__((nonnull(1))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));

struct vImageTransferFunction {
    CGFloat c0;
    CGFloat c1;
    CGFloat c2;
    CGFloat c3;
    CGFloat gamma;
    CGFloat cutoff;
    CGFloat c4;
    CGFloat c5;
};
typedef struct vImageTransferFunction vImageTransferFunction;

struct vImageRGBPrimaries {
    float red_x;
    float green_x;
    float blue_x;
    float white_x;
    float red_y;
    float green_y;
    float blue_y;
    float white_y;
};
typedef struct vImageRGBPrimaries vImageRGBPrimaries;
__attribute__((visibility("default"))) CGColorSpaceRef vImageCreateRGBColorSpaceWithPrimariesAndTransferFunction(const vImageRGBPrimaries *primaries, const vImageTransferFunction *tf, CGColorRenderingIntent intent, vImage_Flags flags, vImage_Error *error) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));

struct vImageWhitePoint {
    float white_x;
    float white_y;
};
typedef struct vImageWhitePoint vImageWhitePoint;
__attribute__((visibility("default"))) CGColorSpaceRef vImageCreateMonochromeColorSpaceWithWhitePointAndTransferFunction(const vImageWhitePoint *whitePoint, const vImageTransferFunction *tf, CGColorRenderingIntent intent, vImage_Flags flags, vImage_Error *error) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImageConverterRef vImageConverter_CreateForCGToCVImageFormat(const vImage_CGImageFormat *srcFormat, vImageCVImageFormatRef destFormat, const CGFloat *backgroundColor, vImage_Flags flags, vImage_Error *error) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImageConverterRef vImageConverter_CreateForCVToCGImageFormat(vImageCVImageFormatRef srcFormat, const vImage_CGImageFormat *destFormat, const CGFloat *backgroundColor, vImage_Flags flags, vImage_Error *error) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImage_Error vImageBuffer_InitForCopyToCVPixelBuffer(vImage_Buffer *buffers, const vImageConverterRef converter, const CVPixelBufferRef pixelBuffer, vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) vImage_Error vImageBuffer_InitForCopyFromCVPixelBuffer(vImage_Buffer *buffers, const vImageConverterRef converter, const CVPixelBufferRef pixelBuffer, vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));

#ifdef __cplusplus
}
#endif
