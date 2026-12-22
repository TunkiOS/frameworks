#pragma once
#include <os/availability.h>
#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>
#include <unistd.h>
#include <TargetConditionals.h>
#include <os/availability.h>

typedef unsigned long vImagePixelCount;

#ifdef __cplusplus
extern "C" {
#endif

struct vImage_Buffer {
    void *data;
    vImagePixelCount height;
    vImagePixelCount width;
    size_t rowBytes;
};
typedef struct vImage_Buffer vImage_Buffer;

struct vImage_AffineTransform {
    float a;
    float b;
    float c;
    float d;
    float tx;
    float ty;
};
typedef struct vImage_AffineTransform vImage_AffineTransform;

#define VIMAGE_AFFINETRANSFORM_DOUBLE_IS_AVAILABLE 1

struct vImage_AffineTransform_Double {
    double a;
    double b;
    double c;
    double d;
    double tx;
    double ty;
};
typedef struct vImage_AffineTransform_Double vImage_AffineTransform_Double;

#define VIMAGE_CGAFFINETRANSFORM_IS_AVAILABLE 1

typedef vImage_AffineTransform_Double vImage_CGAffineTransform;

struct vImage_PerpsectiveTransform {
    float a;
    float b;
    float c;
    float d;
    float tx;
    float ty;
    float vx;
    float vy;
    float v;
};
typedef struct vImage_PerpsectiveTransform vImage_PerpsectiveTransform;
typedef int32_t vImage_WarpInterpolation;

enum {
    kvImageInterpolationNearest API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 0,
    kvImageInterpolationLinear API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 1
};
typedef uint8_t Pixel_8;
typedef float Pixel_F;
typedef uint8_t Pixel_88[2];
typedef uint8_t Pixel_8888[4];
typedef float Pixel_FFFF[4];
typedef uint16_t Pixel_16U;
typedef int16_t Pixel_16S;
typedef int16_t Pixel_16Q12;
typedef uint16_t Pixel_16U16U[2];
typedef int16_t Pixel_16S16S[2];
typedef uint32_t Pixel_32U;
typedef uint16_t Pixel_ARGB_16U[4];
typedef int16_t Pixel_ARGB_16S[4];
typedef uint16_t Pixel_16F;
typedef uint16_t Pixel_16F16F[2];
typedef uint16_t Pixel_ARGB_16F[4];
typedef float Pixel_FF[2];
typedef void *ResamplingFilter;
typedef void *GammaFunction;
typedef ssize_t vImage_Error;

enum {
    kvImageNoError API_AVAILABLE(macos(10.3)) = 0,
    kvImageRoiLargerThanInputBuffer API_AVAILABLE(macos(10.3)) = -21766,
    kvImageInvalidKernelSize API_AVAILABLE(macos(10.3)) = -21767,
    kvImageInvalidEdgeStyle API_AVAILABLE(macos(10.3)) = -21768,
    kvImageInvalidOffset_X API_AVAILABLE(macos(10.3)) = -21769,
    kvImageInvalidOffset_Y API_AVAILABLE(macos(10.3)) = -21770,
    kvImageMemoryAllocationError API_AVAILABLE(macos(10.3)) = -21771,
    kvImageNullPointerArgument API_AVAILABLE(macos(10.3)) = -21772,
    kvImageInvalidParameter API_AVAILABLE(macos(10.3)) = -21773,
    kvImageBufferSizeMismatch API_AVAILABLE(macos(10.3)) = -21774,
    kvImageUnknownFlagsBit API_AVAILABLE(macos(10.3)) = -21775,
    kvImageInternalError API_AVAILABLE(macos(10.3)) = -21776,
    kvImageInvalidRowBytes API_AVAILABLE(macos(10.3)) = -21777,
    kvImageInvalidImageFormat API_AVAILABLE(macos(10.3)) = -21778,
    kvImageColorSyncIsAbsent API_AVAILABLE(macos(10.3)) = -21779,
    kvImageOutOfPlaceOperationRequired API_AVAILABLE(macos(10.3)) = -21780,
    kvImageInvalidImageObject API_AVAILABLE(macos(10.3)) = -21781,
    kvImageInvalidCVImageFormat API_AVAILABLE(macos(10.3)) = -21782,
    kvImageUnsupportedConversion API_AVAILABLE(macos(10.3)) = -21783,
    kvImageCoreVideoIsAbsent API_AVAILABLE(macos(10.3)) = -21784
};
typedef uint32_t vImage_Flags;

enum {
    kvImageNoFlags API_AVAILABLE(macos(10.3)) = 0,
    kvImageLeaveAlphaUnchanged API_AVAILABLE(macos(10.3)) = 1,
    kvImageCopyInPlace API_AVAILABLE(macos(10.3)) = 2,
    kvImageBackgroundColorFill API_AVAILABLE(macos(10.3)) = 4,
    kvImageEdgeExtend API_AVAILABLE(macos(10.3)) = 8,
    kvImageDoNotTile API_AVAILABLE(macos(10.3)) = 16,
    kvImageHighQualityResampling API_AVAILABLE(macos(10.3)) = 32,
    kvImageTruncateKernel API_AVAILABLE(macos(10.4)) = 64,
    kvImageGetTempBufferSize API_AVAILABLE(macos(10.4)) = 128,
    kvImagePrintDiagnosticsToConsole API_AVAILABLE(macos(10.9)) = 256,
    kvImageNoAllocate API_AVAILABLE(macos(10.9)) = 512,
    kvImageHDRContent API_AVAILABLE(macos(10.11)) = 1024,
    kvImageDoNotClamp API_AVAILABLE(macos(10.12)) = 2048,
    kvImageUseFP16Accumulator API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 4096
};
struct __attribute__((objc_bridge(id))) vImageConverter;
typedef struct vImageConverter *vImageConverterRef;
struct __attribute__((objc_bridge(id))) vImageCVImageFormat;
typedef struct vImageCVImageFormat *vImageCVImageFormatRef;
struct __attribute__((objc_bridge(id))) vImageCVImageFormat;
typedef const struct vImageCVImageFormat *vImageConstCVImageFormatRef;

typedef enum {
    kvImageARGB8888 API_AVAILABLE(macos(10.0)) = 0,
    kvImageARGB16U API_AVAILABLE(macos(10.0)) = 1,
    kvImageARGB16Q12 API_AVAILABLE(macos(10.0)) = 2
} vImageARGBType;

typedef enum {
    kvImage422CbYpCrYp8 API_AVAILABLE(macos(10.0)) = 0,
    kvImage422YpCbYpCr8 API_AVAILABLE(macos(10.0)) = 1,
    kvImage422CbYpCrYp8_AA8 API_AVAILABLE(macos(10.0)) = 2,
    kvImage420Yp8_Cb8_Cr8 API_AVAILABLE(macos(10.0)) = 3,
    kvImage420Yp8_CbCr8 API_AVAILABLE(macos(10.0)) = 4,
    kvImage444AYpCbCr8 API_AVAILABLE(macos(10.0)) = 5,
    kvImage444CrYpCb8 API_AVAILABLE(macos(10.0)) = 6,
    kvImage444CbYpCrA8 API_AVAILABLE(macos(10.0)) = 7,
    kvImage444CrYpCb10 API_AVAILABLE(macos(10.0)) = 8,
    kvImage422CrYpCbYpCbYpCbYpCrYpCrYp10 API_AVAILABLE(macos(10.0)) = 9,
    kvImage422CbYpCrYp16 API_AVAILABLE(macos(10.0)) = 13,
    kvImage444AYpCbCr16 API_AVAILABLE(macos(10.0)) = 14
} vImageYpCbCrType;

struct vImage_YpCbCrToARGBMatrix {
    float Yp;
    float Cr_R;
    float Cr_G;
    float Cb_G;
    float Cb_B;
};
typedef struct vImage_YpCbCrToARGBMatrix vImage_YpCbCrToARGBMatrix;
__attribute__((visibility("default"))) extern const vImage_YpCbCrToARGBMatrix *kvImage_YpCbCrToARGBMatrix_ITU_R_601_4 API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) extern const vImage_YpCbCrToARGBMatrix *kvImage_YpCbCrToARGBMatrix_ITU_R_709_2 API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));

struct vImage_YpCbCrToARGB {
    uint8_t opaque[128] __attribute__((aligned(16)));
};
typedef struct vImage_YpCbCrToARGB vImage_YpCbCrToARGB;

struct vImage_ARGBToYpCbCrMatrix {
    float R_Yp;
    float G_Yp;
    float B_Yp;
    float R_Cb;
    float G_Cb;
    float B_Cb_R_Cr;
    float G_Cr;
    float B_Cr;
};
typedef struct vImage_ARGBToYpCbCrMatrix vImage_ARGBToYpCbCrMatrix;
__attribute__((visibility("default"))) extern const vImage_ARGBToYpCbCrMatrix *kvImage_ARGBToYpCbCrMatrix_ITU_R_601_4 API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));
__attribute__((visibility("default"))) extern const vImage_ARGBToYpCbCrMatrix *kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2 API_AVAILABLE(macos(10.10), ios(8.0), watchos(1.0), tvos(8.0));

struct vImage_ARGBToYpCbCr {
    uint8_t opaque[128] __attribute__((aligned(16)));
};
typedef struct vImage_ARGBToYpCbCr vImage_ARGBToYpCbCr;

struct vImage_YpCbCrPixelRange {
    int32_t Yp_bias;
    int32_t CbCr_bias;
    int32_t YpRangeMax;
    int32_t CbCrRangeMax;
    int32_t YpMax;
    int32_t YpMin;
    int32_t CbCrMax;
    int32_t CbCrMin;
};
typedef struct vImage_YpCbCrPixelRange vImage_YpCbCrPixelRange;

#ifdef __cplusplus
}
#endif
