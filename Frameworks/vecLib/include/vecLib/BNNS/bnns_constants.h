#pragma once
#include <os/availability.h>
#include <stdint.h>
#include <Availability.h>
#ifdef __OBJC__

typedef enum : uint32_t {
    BNNSDataTypeFloatBit API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 65536,
    BNNSDataTypeFloat16 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeFloatBit | 16,
    BNNSDataTypeFloat32 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeFloatBit | 32,
    BNNSDataTypeBFloat16 API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = BNNSDataTypeFloatBit | 32768 | 16,
    BNNSDataTypeIntBit API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 131072,
    BNNSDataTypeInt1 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIntBit | 1,
    BNNSDataTypeInt2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIntBit | 2,
    BNNSDataTypeInt4 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIntBit | 4,
    BNNSDataTypeInt8 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeIntBit | 8,
    BNNSDataTypeInt16 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeIntBit | 16,
    BNNSDataTypeInt32 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeIntBit | 32,
    BNNSDataTypeInt64 API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = BNNSDataTypeIntBit | 64,
    BNNSDataTypeUIntBit API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 262144,
    BNNSDataTypeUInt1 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeUIntBit | 1,
    BNNSDataTypeUInt2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeUIntBit | 2,
    BNNSDataTypeUInt3 API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = BNNSDataTypeUIntBit | 3,
    BNNSDataTypeUInt4 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeUIntBit | 4,
    BNNSDataTypeUInt6 API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = BNNSDataTypeUIntBit | 6,
    BNNSDataTypeUInt8 API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = BNNSDataTypeUIntBit | 8,
    BNNSDataTypeUInt16 API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = BNNSDataTypeUIntBit | 16,
    BNNSDataTypeUInt32 API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = BNNSDataTypeUIntBit | 32,
    BNNSDataTypeUInt64 API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = BNNSDataTypeUIntBit | 64,
    BNNSDataTypeIndexedBit API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 524288,
    BNNSDataTypeIndexed1 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIndexedBit | 1,
    BNNSDataTypeIndexed2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIndexedBit | 2,
    BNNSDataTypeIndexed4 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIndexedBit | 4,
    BNNSDataTypeIndexed8 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeIndexedBit | 8,
    BNNSDataTypeMiscellaneousBit API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1048576,
    BNNSDataTypeBoolean API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeMiscellaneousBit | 8
} BNNSDataType;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__

enum {
    BNNSDataTypeFloatBit API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 65536,
    BNNSDataTypeFloat16 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeFloatBit | 16,
    BNNSDataTypeFloat32 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeFloatBit | 32,
    BNNSDataTypeBFloat16 API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = BNNSDataTypeFloatBit | 32768 | 16,
    BNNSDataTypeIntBit API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 131072,
    BNNSDataTypeInt1 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIntBit | 1,
    BNNSDataTypeInt2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIntBit | 2,
    BNNSDataTypeInt4 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIntBit | 4,
    BNNSDataTypeInt8 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeIntBit | 8,
    BNNSDataTypeInt16 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeIntBit | 16,
    BNNSDataTypeInt32 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeIntBit | 32,
    BNNSDataTypeInt64 API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = BNNSDataTypeIntBit | 64,
    BNNSDataTypeUIntBit API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 262144,
    BNNSDataTypeUInt1 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeUIntBit | 1,
    BNNSDataTypeUInt2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeUIntBit | 2,
    BNNSDataTypeUInt3 API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = BNNSDataTypeUIntBit | 3,
    BNNSDataTypeUInt4 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeUIntBit | 4,
    BNNSDataTypeUInt6 API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = BNNSDataTypeUIntBit | 6,
    BNNSDataTypeUInt8 API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = BNNSDataTypeUIntBit | 8,
    BNNSDataTypeUInt16 API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = BNNSDataTypeUIntBit | 16,
    BNNSDataTypeUInt32 API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = BNNSDataTypeUIntBit | 32,
    BNNSDataTypeUInt64 API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = BNNSDataTypeUIntBit | 64,
    BNNSDataTypeIndexedBit API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 524288,
    BNNSDataTypeIndexed1 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIndexedBit | 1,
    BNNSDataTypeIndexed2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIndexedBit | 2,
    BNNSDataTypeIndexed4 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeIndexedBit | 4,
    BNNSDataTypeIndexed8 API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = BNNSDataTypeIndexedBit | 8,
    BNNSDataTypeMiscellaneousBit API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1048576,
    BNNSDataTypeBoolean API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSDataTypeMiscellaneousBit | 8
};
typedef uint32_t BNNSDataType;
#else

typedef enum : uint32_t {
    BNNSPoolingFunctionMax API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 0,
    BNNSPoolingFunctionAverageCountIncludePadding API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSPoolingFunctionAverageCountExcludePadding API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSPoolingFunctionUnMax API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSPoolingFunctionL2Norm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSPoolingFunctionAverage API_DEPRECATED("No longer supported.", macos(10.12, 11.0), ios(10.0, 14.0), watchos(3.0, 7.0), tvos(10.0, 14.0)) = BNNSPoolingFunctionAverageCountIncludePadding
} BNNSPoolingFunction;
#endif
#ifndef __OBJC__

enum {
    BNNSPoolingFunctionMax API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 0,
    BNNSPoolingFunctionAverageCountIncludePadding API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSPoolingFunctionAverageCountExcludePadding API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSPoolingFunctionUnMax API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSPoolingFunctionL2Norm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSPoolingFunctionAverage API_DEPRECATED("No longer supported.", macos(10.12, 11.0), ios(10.0, 14.0), watchos(3.0, 7.0), tvos(10.0, 14.0)) = BNNSPoolingFunctionAverageCountIncludePadding
};
typedef uint32_t BNNSPoolingFunction;
#else

typedef enum : uint32_t {
    BNNSActivationFunctionIdentity API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 0,
    BNNSActivationFunctionRectifiedLinear API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 1,
    BNNSActivationFunctionLeakyRectifiedLinear API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 2,
    BNNSActivationFunctionSigmoid API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 3,
    BNNSActivationFunctionTanh API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 4,
    BNNSActivationFunctionScaledTanh API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 5,
    BNNSActivationFunctionAbs API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 6,
    BNNSActivationFunctionLinear API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 7,
    BNNSActivationFunctionClamp API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 8,
    BNNSActivationFunctionIntegerLinearSaturate API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 9,
    BNNSActivationFunctionIntegerLinearSaturatePerChannel API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 10,
    BNNSActivationFunctionSoftmax API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 11,
    BNNSActivationFunctionGELUApproximation API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 12,
    BNNSActivationFunctionGumbel API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 13,
    BNNSActivationFunctionGumbelMax API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 14,
    BNNSActivationFunctionHardSigmoid API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 15,
    BNNSActivationFunctionSoftplus API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 16,
    BNNSActivationFunctionSoftsign API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 17,
    BNNSActivationFunctionELU API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 18,
    BNNSActivationFunctionClampedLeakyRectifiedLinear API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 19,
    BNNSActivationFunctionLinearWithBias API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 20,
    BNNSActivationFunctionLogSoftmax API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 21,
    BNNSActivationFunctionLogSigmoid API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 22,
    BNNSActivationFunctionSELU API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 23,
    BNNSActivationFunctionCELU API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 24,
    BNNSActivationFunctionHardShrink API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 25,
    BNNSActivationFunctionSoftShrink API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 26,
    BNNSActivationFunctionTanhShrink API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 27,
    BNNSActivationFunctionThreshold API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 28,
    BNNSActivationFunctionPReLUPerChannel API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 29,
    BNNSActivationFunctionGELUApproximation2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 30,
    BNNSActivationFunctionHardSwish API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = BNNSActivationFunctionGELUApproximation2,
    BNNSActivationFunctionSiLU API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 31,
    BNNSActivationFunctionReLU6 API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 32,
    BNNSActivationFunctionErf API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 33,
    BNNSActivationFunctionGELU API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 34,
    BNNSActivationFunctionGELUApproximationSigmoid API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 35
} BNNSActivationFunction;
#endif
#ifndef __OBJC__

enum {
    BNNSActivationFunctionIdentity API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 0,
    BNNSActivationFunctionRectifiedLinear API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 1,
    BNNSActivationFunctionLeakyRectifiedLinear API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 2,
    BNNSActivationFunctionSigmoid API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 3,
    BNNSActivationFunctionTanh API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 4,
    BNNSActivationFunctionScaledTanh API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 5,
    BNNSActivationFunctionAbs API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 6,
    BNNSActivationFunctionLinear API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 7,
    BNNSActivationFunctionClamp API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 8,
    BNNSActivationFunctionIntegerLinearSaturate API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 9,
    BNNSActivationFunctionIntegerLinearSaturatePerChannel API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 10,
    BNNSActivationFunctionSoftmax API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = 11,
    BNNSActivationFunctionGELUApproximation API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 12,
    BNNSActivationFunctionGumbel API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 13,
    BNNSActivationFunctionGumbelMax API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 14,
    BNNSActivationFunctionHardSigmoid API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 15,
    BNNSActivationFunctionSoftplus API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 16,
    BNNSActivationFunctionSoftsign API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 17,
    BNNSActivationFunctionELU API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 18,
    BNNSActivationFunctionClampedLeakyRectifiedLinear API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 19,
    BNNSActivationFunctionLinearWithBias API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 20,
    BNNSActivationFunctionLogSoftmax API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 21,
    BNNSActivationFunctionLogSigmoid API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 22,
    BNNSActivationFunctionSELU API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 23,
    BNNSActivationFunctionCELU API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 24,
    BNNSActivationFunctionHardShrink API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 25,
    BNNSActivationFunctionSoftShrink API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 26,
    BNNSActivationFunctionTanhShrink API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 27,
    BNNSActivationFunctionThreshold API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 28,
    BNNSActivationFunctionPReLUPerChannel API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 29,
    BNNSActivationFunctionGELUApproximation2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 30,
    BNNSActivationFunctionHardSwish API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = BNNSActivationFunctionGELUApproximation2,
    BNNSActivationFunctionSiLU API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 31,
    BNNSActivationFunctionReLU6 API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 32,
    BNNSActivationFunctionErf API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 33,
    BNNSActivationFunctionGELU API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 34,
    BNNSActivationFunctionGELUApproximationSigmoid API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 35
};
typedef uint32_t BNNSActivationFunction;
#else

typedef enum : uint32_t {
    BNNSFlagsUseClientPtr API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 1
} BNNSFlags;
#endif
#ifndef __OBJC__

enum {
    BNNSFlagsUseClientPtr API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = 1
};
typedef uint32_t BNNSFlags;
#else

typedef enum : uint32_t {
    BNNSLossFunctionSoftmaxCrossEntropy API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSLossFunctionSigmoidCrossEntropy API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSLossFunctionMeanSquareError API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSLossFunctionHuber API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSLossFunctionYolo API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 5,
    BNNSLossFunctionLog API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 6,
    BNNSLossFunctionCosineDistance API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 7,
    BNNSLossFunctionHinge API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 8,
    BNNSLossFunctionMeanAbsoluteError API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 9,
    BNNSLossFunctionCategoricalCrossEntropy API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 10
} BNNSLossFunction;
#endif
#ifndef __OBJC__

enum {
    BNNSLossFunctionSoftmaxCrossEntropy API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSLossFunctionSigmoidCrossEntropy API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSLossFunctionMeanSquareError API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSLossFunctionHuber API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSLossFunctionYolo API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 5,
    BNNSLossFunctionLog API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 6,
    BNNSLossFunctionCosineDistance API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 7,
    BNNSLossFunctionHinge API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 8,
    BNNSLossFunctionMeanAbsoluteError API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 9,
    BNNSLossFunctionCategoricalCrossEntropy API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 10
};
typedef uint32_t BNNSLossFunction;
#else

typedef enum : uint32_t {
    BNNSLossReductionNone API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSLossReductionSum API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSLossReductionWeightedMean API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSLossReductionMean API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSLossReductionNonZeroWeightMean API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4
} BNNSLossReductionFunction;
#endif
#ifndef __OBJC__

enum {
    BNNSLossReductionNone API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSLossReductionSum API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSLossReductionWeightedMean API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSLossReductionMean API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSLossReductionNonZeroWeightMean API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4
};
typedef uint32_t BNNSLossReductionFunction;
#else

typedef enum : uint32_t {
    BNNSArithmeticAdd API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSArithmeticSubtract API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSArithmeticMultiply API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSArithmeticDivide API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSArithmeticSquareRoot API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSArithmeticReciprocalSquareRoot API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 5,
    BNNSArithmeticCeil API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 6,
    BNNSArithmeticFloor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 7,
    BNNSArithmeticRound API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 8,
    BNNSArithmeticSin API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 9,
    BNNSArithmeticCos API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 10,
    BNNSArithmeticTan API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 11,
    BNNSArithmeticAsin API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 12,
    BNNSArithmeticAcos API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 13,
    BNNSArithmeticAtan API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 14,
    BNNSArithmeticSinh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 15,
    BNNSArithmeticCosh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 16,
    BNNSArithmeticTanh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 17,
    BNNSArithmeticAsinh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 18,
    BNNSArithmeticAcosh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 19,
    BNNSArithmeticAtanh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 20,
    BNNSArithmeticPow API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 21,
    BNNSArithmeticExp API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 22,
    BNNSArithmeticExp2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 23,
    BNNSArithmeticLog API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 24,
    BNNSArithmeticLog2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 25,
    BNNSArithmeticMultiplyNoNaN API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 26,
    BNNSArithmeticDivideNoNaN API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 27,
    BNNSArithmeticMultiplyAdd API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 28,
    BNNSArithmeticMinimum API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 29,
    BNNSArithmeticMaximum API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 30,
    BNNSArithmeticSelect API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 31,
    BNNSArithmeticAbs API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 32,
    BNNSArithmeticSign API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 33,
    BNNSArithmeticNegate API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 34,
    BNNSArithmeticReciprocal API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 35,
    BNNSArithmeticSquare API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 36,
    BNNSArithmeticFloorDivide API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 37,
    BNNSArithmeticTruncDivide API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 38,
    BNNSArithmeticTruncRemainder API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 39,
    BNNSArithmeticErf API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 40
} BNNSArithmeticFunction;
#endif
#ifndef __OBJC__

enum {
    BNNSArithmeticAdd API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSArithmeticSubtract API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSArithmeticMultiply API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSArithmeticDivide API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSArithmeticSquareRoot API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSArithmeticReciprocalSquareRoot API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 5,
    BNNSArithmeticCeil API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 6,
    BNNSArithmeticFloor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 7,
    BNNSArithmeticRound API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 8,
    BNNSArithmeticSin API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 9,
    BNNSArithmeticCos API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 10,
    BNNSArithmeticTan API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 11,
    BNNSArithmeticAsin API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 12,
    BNNSArithmeticAcos API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 13,
    BNNSArithmeticAtan API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 14,
    BNNSArithmeticSinh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 15,
    BNNSArithmeticCosh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 16,
    BNNSArithmeticTanh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 17,
    BNNSArithmeticAsinh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 18,
    BNNSArithmeticAcosh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 19,
    BNNSArithmeticAtanh API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 20,
    BNNSArithmeticPow API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 21,
    BNNSArithmeticExp API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 22,
    BNNSArithmeticExp2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 23,
    BNNSArithmeticLog API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 24,
    BNNSArithmeticLog2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 25,
    BNNSArithmeticMultiplyNoNaN API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 26,
    BNNSArithmeticDivideNoNaN API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 27,
    BNNSArithmeticMultiplyAdd API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 28,
    BNNSArithmeticMinimum API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 29,
    BNNSArithmeticMaximum API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 30,
    BNNSArithmeticSelect API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 31,
    BNNSArithmeticAbs API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 32,
    BNNSArithmeticSign API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 33,
    BNNSArithmeticNegate API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 34,
    BNNSArithmeticReciprocal API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 35,
    BNNSArithmeticSquare API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 36,
    BNNSArithmeticFloorDivide API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 37,
    BNNSArithmeticTruncDivide API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 38,
    BNNSArithmeticTruncRemainder API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 39,
    BNNSArithmeticErf API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 40
};
typedef uint32_t BNNSArithmeticFunction;
#else

typedef enum : uint32_t {
    BNNSConstant API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSSample API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSParameter API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2
} BNNSDescriptorType;
#endif
#ifndef __OBJC__

enum {
    BNNSConstant API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSSample API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSParameter API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2
};
typedef uint32_t BNNSDescriptorType;
#else

typedef enum : uint32_t {
    BNNSOptimizerFunctionSGDMomentum API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSOptimizerFunctionAdam API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSOptimizerFunctionRMSProp API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSOptimizerFunctionAdamW API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 4,
    BNNSOptimizerFunctionAdamAMSGrad API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 5,
    BNNSOptimizerFunctionAdamWAMSGrad API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 6,
    BNNSOptimizerFunctionSGDMomentumWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 7,
    BNNSOptimizerFunctionAdamWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 8,
    BNNSOptimizerFunctionRMSPropWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 9,
    BNNSOptimizerFunctionAdamWWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 10,
    BNNSOptimizerFunctionAdamAMSGradWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 11,
    BNNSOptimizerFunctionAdamWAMSGradWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 12
} BNNSOptimizerFunction;
#endif
#ifndef __OBJC__

enum {
    BNNSOptimizerFunctionSGDMomentum API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSOptimizerFunctionAdam API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSOptimizerFunctionRMSProp API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSOptimizerFunctionAdamW API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 4,
    BNNSOptimizerFunctionAdamAMSGrad API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 5,
    BNNSOptimizerFunctionAdamWAMSGrad API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 6,
    BNNSOptimizerFunctionSGDMomentumWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 7,
    BNNSOptimizerFunctionAdamWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 8,
    BNNSOptimizerFunctionRMSPropWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 9,
    BNNSOptimizerFunctionAdamWWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 10,
    BNNSOptimizerFunctionAdamAMSGradWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 11,
    BNNSOptimizerFunctionAdamWAMSGradWithClipping API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 12
};
typedef uint32_t BNNSOptimizerFunction;
#else

typedef enum : uint32_t {
    BNNSOptimizerRegularizationNone API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSOptimizerRegularizationL1 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSOptimizerRegularizationL2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2
} BNNSOptimizerRegularizationFunction;
#endif
#ifndef __OBJC__

enum {
    BNNSOptimizerRegularizationNone API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSOptimizerRegularizationL1 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSOptimizerRegularizationL2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2
};
typedef uint32_t BNNSOptimizerRegularizationFunction;
#else

typedef enum : uint32_t {
    BNNSSGDMomentumVariant0 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSSGDMomentumVariant1 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSSGDMomentumVariant2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2
} BNNSOptimizerSGDMomentumVariant;
#endif
#ifndef __OBJC__

enum {
    BNNSSGDMomentumVariant0 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSSGDMomentumVariant1 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSSGDMomentumVariant2 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2
};
typedef uint32_t BNNSOptimizerSGDMomentumVariant;
#else

typedef enum : uint32_t {
    BNNSOptimizerClippingNone API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 0,
    BNNSOptimizerClippingByValue API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 1,
    BNNSOptimizerClippingByNorm API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 2,
    BNNSOptimizerClippingByGlobalNorm API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 3
} BNNSOptimizerClippingFunction;
#endif
#ifndef __OBJC__

enum {
    BNNSOptimizerClippingNone API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 0,
    BNNSOptimizerClippingByValue API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 1,
    BNNSOptimizerClippingByNorm API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 2,
    BNNSOptimizerClippingByGlobalNorm API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 3
};
typedef uint32_t BNNSOptimizerClippingFunction;
#else

typedef enum : uint32_t {
    BNNSL2Norm API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 1
} BNNSNormType;
#endif
#ifndef __OBJC__

enum {
    BNNSL2Norm API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 1
};
typedef uint32_t BNNSNormType;
#else

typedef enum : uint32_t {
    BNNSConvolution API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSFullyConnected API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSBatchNorm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSInstanceNorm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSLayerNorm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSGroupNorm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 5,
    BNNSTransposedConvolution API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 6,
    BNNSQuantization API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 7,
    BNNSArithmetic API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 8
} BNNSFilterType;
#endif
#ifndef __OBJC__

enum {
    BNNSConvolution API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSFullyConnected API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSBatchNorm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSInstanceNorm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSLayerNorm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSGroupNorm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 5,
    BNNSTransposedConvolution API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 6,
    BNNSQuantization API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 7,
    BNNSArithmetic API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 8
};
typedef uint32_t BNNSFilterType;
#else

typedef enum : uint32_t {
    BNNSReduceFunctionMax API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSReduceFunctionMin API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSReduceFunctionArgMax API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSReduceFunctionArgMin API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSReduceFunctionMean API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSReduceFunctionMeanNonZero API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 5,
    BNNSReduceFunctionSum API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 6,
    BNNSReduceFunctionSumSquare API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 7,
    BNNSReduceFunctionSumLog API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 8,
    BNNSReduceFunctionL1Norm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 9,
    BNNSReduceFunctionLogicalOr API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 10,
    BNNSReduceFunctionLogicalAnd API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 11,
    BNNSReduceFunctionL2Norm API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 12,
    BNNSReduceFunctionLogSumExp API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 13,
    BNNSReduceFunctionProduct API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 14,
    BNNSReduceFunctionNone API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 15,
    BNNSReduceFunctionLogSum API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 16,
    BNNSReduceFunctionAny API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSReduceFunctionLogicalOr,
    BNNSReduceFunctionAll API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSReduceFunctionLogicalAnd
} BNNSReduceFunction;
#endif
#ifndef __OBJC__

enum {
    BNNSReduceFunctionMax API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSReduceFunctionMin API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSReduceFunctionArgMax API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSReduceFunctionArgMin API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSReduceFunctionMean API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSReduceFunctionMeanNonZero API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 5,
    BNNSReduceFunctionSum API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 6,
    BNNSReduceFunctionSumSquare API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 7,
    BNNSReduceFunctionSumLog API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 8,
    BNNSReduceFunctionL1Norm API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 9,
    BNNSReduceFunctionLogicalOr API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 10,
    BNNSReduceFunctionLogicalAnd API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 11,
    BNNSReduceFunctionL2Norm API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 12,
    BNNSReduceFunctionLogSumExp API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 13,
    BNNSReduceFunctionProduct API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 14,
    BNNSReduceFunctionNone API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 15,
    BNNSReduceFunctionLogSum API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 16,
    BNNSReduceFunctionAny API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSReduceFunctionLogicalOr,
    BNNSReduceFunctionAll API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = BNNSReduceFunctionLogicalAnd
};
typedef uint32_t BNNSReduceFunction;
#else

typedef enum : uint32_t {
    BNNSLayerFlagsLSTMBidirectional API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSLayerFlagsLSTMDefaultActivations API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2
} BNNSLayerFlags;
#endif
#ifndef __OBJC__

enum {
    BNNSLayerFlagsLSTMBidirectional API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSLayerFlagsLSTMDefaultActivations API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2
};
typedef uint32_t BNNSLayerFlags;
#else

typedef enum : uint32_t {
    BNNSDataLayoutVector API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 65536,
    BNNSDataLayout1DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 98304,
    BNNSDataLayout1DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 98305,
    BNNSDataLayoutRowMajorMatrix API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 131072,
    BNNSDataLayoutColumnMajorMatrix API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 131073,
    BNNSDataLayout2DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 163840,
    BNNSDataLayout2DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 163841,
    BNNSDataLayoutFullyConnectedSparse API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 135169,
    BNNSDataLayoutImageCHW API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) = 196608,
    BNNSDataLayoutSNE API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 196609,
    BNNSDataLayoutNSE API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 196610,
    BNNSDataLayoutMHA_DHK API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 196611,
    BNNSDataLayout3DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 229376,
    BNNSDataLayout3DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 229377,
    BNNSDataLayoutConvolutionWeightsOIHW API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 262144,
    BNNSDataLayoutConvolutionWeightsOIHrWr API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 262145,
    BNNSDataLayoutConvolutionWeightsIOHrWr API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 262146,
    BNNSDataLayoutConvolutionWeightsOIHW_Pack32 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 262160,
    BNNSDataLayout4DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 294912,
    BNNSDataLayout4DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 294913,
    BNNSDataLayout5DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 360448,
    BNNSDataLayout5DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 360449,
    BNNSDataLayout6DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 425984,
    BNNSDataLayout6DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 425985,
    BNNSDataLayout7DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 491520,
    BNNSDataLayout7DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 491521,
    BNNSDataLayout8DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 557056,
    BNNSDataLayout8DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 557057
} BNNSDataLayout;
#endif
#ifndef __OBJC__

enum {
    BNNSDataLayoutVector API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 65536,
    BNNSDataLayout1DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 98304,
    BNNSDataLayout1DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 98305,
    BNNSDataLayoutRowMajorMatrix API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 131072,
    BNNSDataLayoutColumnMajorMatrix API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 131073,
    BNNSDataLayout2DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 163840,
    BNNSDataLayout2DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 163841,
    BNNSDataLayoutFullyConnectedSparse API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 135169,
    BNNSDataLayoutImageCHW API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) = 196608,
    BNNSDataLayoutSNE API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 196609,
    BNNSDataLayoutNSE API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 196610,
    BNNSDataLayoutMHA_DHK API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 196611,
    BNNSDataLayout3DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 229376,
    BNNSDataLayout3DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 229377,
    BNNSDataLayoutConvolutionWeightsOIHW API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 262144,
    BNNSDataLayoutConvolutionWeightsOIHrWr API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 262145,
    BNNSDataLayoutConvolutionWeightsIOHrWr API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 262146,
    BNNSDataLayoutConvolutionWeightsOIHW_Pack32 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 262160,
    BNNSDataLayout4DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 294912,
    BNNSDataLayout4DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 294913,
    BNNSDataLayout5DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 360448,
    BNNSDataLayout5DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 360449,
    BNNSDataLayout6DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 425984,
    BNNSDataLayout6DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 425985,
    BNNSDataLayout7DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 491520,
    BNNSDataLayout7DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 491521,
    BNNSDataLayout8DLastMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 557056,
    BNNSDataLayout8DFirstMajor API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 557057
};
typedef uint32_t BNNSDataLayout;
#else

typedef enum : uint32_t {
    BNNSInterpolationMethodNearest API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSInterpolationMethodLinear API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1
} BNNSInterpolationMethod;
#endif
#ifndef __OBJC__

enum {
    BNNSInterpolationMethodNearest API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSInterpolationMethodLinear API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1
};
typedef uint32_t BNNSInterpolationMethod;
#else

typedef enum : uint32_t {
    BNNSLinearSamplingDefault API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 0,
    BNNSLinearSamplingAlignCorners API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 1,
    BNNSLinearSamplingUnalignCorners API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 2,
    BNNSLinearSamplingStrictAlignCorners API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 3,
    BNNSLinearSamplingOffsetCorners API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 4
} BNNSLinearSamplingMode;
#endif
#ifndef __OBJC__

enum {
    BNNSLinearSamplingDefault API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 0,
    BNNSLinearSamplingAlignCorners API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 1,
    BNNSLinearSamplingUnalignCorners API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 2,
    BNNSLinearSamplingStrictAlignCorners API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 3,
    BNNSLinearSamplingOffsetCorners API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 4
};
typedef uint32_t BNNSLinearSamplingMode;
#else

typedef enum : uint32_t {
    BNNSCornersHeightFirst API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 0,
    BNNSCornersWidthFirst API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 1,
    BNNSCenterSizeHeightFirst API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 2,
    BNNSCenterSizeWidthFirst API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 3
} BNNSBoxCoordinateMode;
#endif
#ifndef __OBJC__

enum {
    BNNSCornersHeightFirst API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 0,
    BNNSCornersWidthFirst API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 1,
    BNNSCenterSizeHeightFirst API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 2,
    BNNSCenterSizeWidthFirst API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 3
};
typedef uint32_t BNNSBoxCoordinateMode;
#else

typedef enum : uint32_t {
    BNNSPaddingModeConstant API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSPaddingModeReflect API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSPaddingModeSymmetric API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2
} BNNSPaddingMode;
#endif
#ifndef __OBJC__

enum {
    BNNSPaddingModeConstant API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSPaddingModeReflect API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSPaddingModeSymmetric API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2
};
typedef uint32_t BNNSPaddingMode;
#else

typedef enum : uint32_t {
    BNNSRelationalOperatorEqual API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSRelationalOperatorLess API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSRelationalOperatorLessEqual API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSRelationalOperatorGreater API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSRelationalOperatorGreaterEqual API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSRelationalOperatorNotEqual API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 5,
    BNNSRelationalOperatorLogicalAND API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 6,
    BNNSRelationalOperatorLogicalOR API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 7,
    BNNSRelationalOperatorLogicalNOT API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 8,
    BNNSRelationalOperatorLogicalNAND API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 9,
    BNNSRelationalOperatorLogicalNOR API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 10,
    BNNSRelationalOperatorLogicalXOR API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 11
} BNNSRelationalOperator;
#endif
#ifndef __OBJC__

enum {
    BNNSRelationalOperatorEqual API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSRelationalOperatorLess API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    BNNSRelationalOperatorLessEqual API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    BNNSRelationalOperatorGreater API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    BNNSRelationalOperatorGreaterEqual API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    BNNSRelationalOperatorNotEqual API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 5,
    BNNSRelationalOperatorLogicalAND API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 6,
    BNNSRelationalOperatorLogicalOR API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 7,
    BNNSRelationalOperatorLogicalNOT API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 8,
    BNNSRelationalOperatorLogicalNAND API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 9,
    BNNSRelationalOperatorLogicalNOR API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 10,
    BNNSRelationalOperatorLogicalXOR API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 11
};
typedef uint32_t BNNSRelationalOperator;
#else

typedef enum : uint32_t {
    BNNSPointerSpecifierAlpha API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSPointerSpecifierBeta API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1
} BNNSPointerSpecifier;
#endif
#ifndef __OBJC__

enum {
    BNNSPointerSpecifierAlpha API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSPointerSpecifierBeta API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1
};
typedef uint32_t BNNSPointerSpecifier;
#else

typedef enum : uint32_t {
    BNNSNDArrayFlagBackpropSet API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSNDArrayFlagBackpropAccumulate API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1
} BNNSNDArrayFlags;
#endif
#ifndef __OBJC__

enum {
    BNNSNDArrayFlagBackpropSet API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    BNNSNDArrayFlagBackpropAccumulate API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1
};
typedef uint32_t BNNSNDArrayFlags;
#else

typedef enum : uint32_t {
    BNNSEmbeddingFlagScaleGradientByFrequency API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 1
} BNNSEmbeddingFlags;
#endif
#ifndef __OBJC__

enum {
    BNNSEmbeddingFlagScaleGradientByFrequency API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 1
};
typedef uint32_t BNNSEmbeddingFlags;
#else

typedef enum : uint32_t {
    BNNSQuantizerFunctionQuantize API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 0,
    BNNSQuantizerFunctionDequantize API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 1
} BNNSQuantizerFunction;
#endif
#ifndef __OBJC__

enum {
    BNNSQuantizerFunctionQuantize API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 0,
    BNNSQuantizerFunctionDequantize API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 1
};
typedef uint32_t BNNSQuantizerFunction;
#else

typedef enum : uint32_t {
    BNNSRandomGeneratorMethodAES_CTR API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 0
} BNNSRandomGeneratorMethod;
#endif
#ifndef __OBJC__

enum {
    BNNSRandomGeneratorMethodAES_CTR API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) = 0
};
typedef uint32_t BNNSRandomGeneratorMethod;
#else

typedef enum : uint32_t {
    BNNSSparsityTypeUnstructured API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 0
} BNNSSparsityType;
#endif
#ifndef __OBJC__

enum {
    BNNSSparsityTypeUnstructured API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 0
};
typedef uint32_t BNNSSparsityType;
#else

typedef enum : uint32_t {
    BNNSTargetSystemGeneric API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 0
} BNNSTargetSystem;
#endif
#ifndef __OBJC__

enum {
    BNNSTargetSystemGeneric API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 0
};
typedef uint32_t BNNSTargetSystem;
#else

typedef enum : uint32_t {
    BNNSShuffleTypePixelShuffleNCHW API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 0,
    BNNSShuffleTypePixelUnshuffleNCHW API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 1,
    BNNSShuffleTypeDepthToSpaceNCHW API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 2,
    BNNSShuffleTypeSpaceToDepthNCHW API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 3
} BNNSShuffleType;
#endif
#ifndef __OBJC__

enum {
    BNNSShuffleTypePixelShuffleNCHW API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 0,
    BNNSShuffleTypePixelUnshuffleNCHW API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) = 1,
    BNNSShuffleTypeDepthToSpaceNCHW API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 2,
    BNNSShuffleTypeSpaceToDepthNCHW API_AVAILABLE(macos(13.3), ios(16.4), watchos(9.4), tvos(16.4)) = 3
};
typedef uint32_t BNNSShuffleType;
#endif

#ifdef __cplusplus
}
#endif
