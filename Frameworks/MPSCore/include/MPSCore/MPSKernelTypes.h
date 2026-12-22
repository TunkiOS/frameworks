#pragma once
#include <os/availability.h>

#define MPSKernelTypes_h 1

#include <MPSCore/MPSFunctionConstantIndices.h>

typedef enum : uint32_t {
    MPSDeviceCapsNull = 0,
    MPSDeviceSupportsReadableArrayOfTextures = 1 << 0,
    MPSDeviceSupportsWritableArrayOfTextures = 1 << 1,
    MPSDeviceSupportsReadWriteTextures = 1 << 2,
    MPSDeviceSupportsSimdgroupBarrier = 1 << 3,
    MPSDeviceSupportsQuadShuffle = 1 << 4,
    MPSDeviceSupportsSimdShuffle = 1 << 5,
    MPSDeviceSupportsSimdReduction = 1 << 6,
    MPSDeviceSupportsFloat32Filtering = 1 << 7,
    MPSDeviceSupportsNorm16BicubicFiltering = 1 << 8,
    MPSDeviceSupportsFloat16BicubicFiltering = 1 << 9,
    MPSDeviceIsAppleDevice = 1 << 10,
    MPSDeviceSupportsSimdShuffleAndFill = 1 << 11,
    MPSDeviceSupportsBFloat16Arithmetic = 1 << 12,
    MPSDeviceCapsLast = 1 << 13
} MPSDeviceCapsValues;
typedef uint32_t MPSDeviceCaps;

typedef enum {
    MPSCustomKernelIndexDestIndex = 0,
    MPSCustomKernelIndexSrc0Index = 0,
    MPSCustomKernelIndexSrc1Index = 1,
    MPSCustomKernelIndexSrc2Index = 2,
    MPSCustomKernelIndexSrc3Index = 3,
    MPSCustomKernelIndexSrc4Index = 4,
    MPSCustomKernelIndexUserDataIndex = 30
} MPSCustomKernelIndex;

typedef struct {
    uint32_t rowOffset;
    uint32_t columnOffset;
} MPSMatrixOffset;

#include <simd/simd.h>

typedef struct {
    uint16_t divisor;
    uint16_t recip;
    uint16_t addend;
    uint16_t shift;
} MPSIntegerDivisionParams;

typedef struct {
    vector_short2 kernelOrigin;
    vector_ushort2 kernelPhase;
    vector_ushort2 kernelSize;
    vector_short2 offset;
    vector_ushort2 stride;
    vector_ushort2 dilationRate;
    uint16_t featureChannelOffset;
    uint16_t featureChannels;
    uint16_t imageArrayOffset;
    uint16_t imageArraySize;
} MPSCustomKernelSourceInfo;

typedef struct {
    vector_ushort4 clipOrigin;
    vector_ushort4 clipSize;
    uint16_t destinationFeatureChannels;
    uint16_t destImageArraySize;
    uint16_t sourceImageCount;
    uint16_t threadgroupSize;
    uint16_t subbatchIndex;
    uint16_t subbatchStride;
    MPSIntegerDivisionParams idiv;
} MPSCustomKernelInfo;

typedef enum : uint32_t {
    MPSImageType2d,
    MPSImageType2d_array,
    MPSImageTypeArray2d,
    MPSImageTypeArray2d_array,
    MPSImageType_ArrayMask = 1,
    MPSImageType_BatchMask = 2,
    MPSImageType_typeMask = 3,
    MPSImageType_noAlpha = 4,
    MPSImageType_texelFormatMask = 56,
    MPSImageType_texelFormatShift = 3,
    MPSImageType_texelFormatStandard = 0 << MPSImageType_texelFormatShift,
    MPSImageType_texelFormatUnorm8 = 1 << MPSImageType_texelFormatShift,
    MPSImageType_texelFormatFloat16 = 2 << MPSImageType_texelFormatShift,
    MPSImageType_texelFormatBFloat16 = 3 << MPSImageType_texelFormatShift,
    MPSImageType_bitCount = 6,
    MPSImageType_mask = (1U << MPSImageType_bitCount) - 1U,
    MPSImageType2d_noAlpha = MPSImageType2d | MPSImageType_noAlpha,
    MPSImageType2d_array_noAlpha = MPSImageType2d_array | MPSImageType_noAlpha,
    MPSImageTypeArray2d_noAlpha = MPSImageType2d | MPSImageType_BatchMask | MPSImageType_noAlpha,
    MPSImageTypeArray2d_array_noAlpha = MPSImageType2d_array | MPSImageType_BatchMask | MPSImageType_noAlpha
} MPSImageType;
#ifdef __OBJC__
@class MPSImage;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
MPSImageType MPSGetImageType(MPSImage * _Nonnull image);
#endif

#ifdef __cplusplus
}
#endif

#include <stdint.h>

typedef int64_t MPSFunctionConstant;
typedef uint32_t MPSFunctionConstantInMetal;

#ifdef __cplusplus
extern "C" {
#endif

static const MPSFunctionConstant MPSFunctionConstantNone = -1LL;
static const MPSFunctionConstant MPSFunctionConstantNoneArray[2] = {-1LL, -1LL};

struct MPSCustomKernelArgumentCount {
    unsigned long destinationTextureCount;
    unsigned long sourceTextureCount;
    unsigned long broadcastTextureCount;
};
typedef struct MPSCustomKernelArgumentCount MPSCustomKernelArgumentCount;

#ifdef __cplusplus
}
#endif
