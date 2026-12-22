#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>

@class MLCTensor;
typedef void (^MLCGraphCompletionHandler)(MLCTensor * _Nullable __autoreleasing, NSError * _Nullable __strong, NSTimeInterval);

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MLCDataType : int32_t;
typedef enum MLCDataType MLCDataType API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCDataType : int32_t {
    MLCDataTypeInvalid NS_SWIFT_UNAVAILABLE("Not available in Swift.") = 0,
    MLCDataTypeFloat32 = 1,
    MLCDataTypeFloat16 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 3,
    MLCDataTypeBoolean = 4,
    MLCDataTypeInt64 = 5,
    MLCDataTypeInt32 = 7,
    MLCDataTypeInt8 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 8,
    MLCDataTypeUInt8 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) __attribute__((swift_name("uint8"))) = 9,
    MLCDataTypeCount NS_SWIFT_UNAVAILABLE("Not available in Swift.")
};
enum __attribute__((enum_extensibility(open))) MLCRandomInitializerType : int32_t;
typedef enum MLCRandomInitializerType MLCRandomInitializerType API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCRandomInitializerType : int32_t {
    MLCRandomInitializerTypeInvalid NS_SWIFT_UNAVAILABLE("Not available in Swift.") = 0,
    MLCRandomInitializerTypeUniform = 1,
    MLCRandomInitializerTypeGlorotUniform = 2,
    MLCRandomInitializerTypeXavier = 3,
    MLCRandomInitializerTypeCount NS_SWIFT_UNAVAILABLE("Not available in Swift.")
};
enum __attribute__((enum_extensibility(open))) MLCDeviceType : int32_t;
typedef enum MLCDeviceType MLCDeviceType API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCDeviceType : int32_t {
    MLCDeviceTypeCPU __attribute__((swift_name("cpu"))) = 0,
    MLCDeviceTypeGPU __attribute__((swift_name("gpu"))) = 1,
    MLCDeviceTypeAny = 2,
    MLCDeviceTypeANE API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) __attribute__((swift_name("ane"))) = 3,
    MLCDeviceTypeCount NS_SWIFT_UNAVAILABLE("Not available in Swift.")
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MLCGraphCompilationOptions : uint64_t;
typedef enum MLCGraphCompilationOptions MLCGraphCompilationOptions API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCGraphCompilationOptions : uint64_t {
    MLCGraphCompilationOptionsNone = 0,
    MLCGraphCompilationOptionsDebugLayers = 1,
    MLCGraphCompilationOptionsDisableLayerFusion = 2,
    MLCGraphCompilationOptionsLinkGraphs = 4,
    MLCGraphCompilationOptionsComputeAllGradients = 8
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MLCExecutionOptions : uint64_t;
typedef enum MLCExecutionOptions MLCExecutionOptions API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCExecutionOptions : uint64_t {
    MLCExecutionOptionsNone = 0,
    MLCExecutionOptionsSkipWritingInputDataToDevice = 1,
    MLCExecutionOptionsSynchronous = 2,
    MLCExecutionOptionsProfiling = 4,
    MLCExecutionOptionsForwardForInference = 8,
    MLCExecutionOptionsPerLayerProfiling API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 16
};
enum __attribute__((enum_extensibility(open))) MLCArithmeticOperation : int32_t;
typedef enum MLCArithmeticOperation MLCArithmeticOperation API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCArithmeticOperation : int32_t {
    MLCArithmeticOperationAdd = 0,
    MLCArithmeticOperationSubtract = 1,
    MLCArithmeticOperationMultiply = 2,
    MLCArithmeticOperationDivide = 3,
    MLCArithmeticOperationFloor = 4,
    MLCArithmeticOperationRound = 5,
    MLCArithmeticOperationCeil = 6,
    MLCArithmeticOperationSqrt = 7,
    MLCArithmeticOperationRsqrt = 8,
    MLCArithmeticOperationSin = 9,
    MLCArithmeticOperationCos = 10,
    MLCArithmeticOperationTan = 11,
    MLCArithmeticOperationAsin = 12,
    MLCArithmeticOperationAcos = 13,
    MLCArithmeticOperationAtan = 14,
    MLCArithmeticOperationSinh = 15,
    MLCArithmeticOperationCosh = 16,
    MLCArithmeticOperationTanh = 17,
    MLCArithmeticOperationAsinh = 18,
    MLCArithmeticOperationAcosh = 19,
    MLCArithmeticOperationAtanh = 20,
    MLCArithmeticOperationPow = 21,
    MLCArithmeticOperationExp = 22,
    MLCArithmeticOperationExp2 = 23,
    MLCArithmeticOperationLog = 24,
    MLCArithmeticOperationLog2 = 25,
    MLCArithmeticOperationMultiplyNoNaN API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) = 26,
    MLCArithmeticOperationDivideNoNaN API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) = 27,
    MLCArithmeticOperationMin API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) = 28,
    MLCArithmeticOperationMax API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) = 29,
    MLCArithmeticOperationCount NS_SWIFT_UNAVAILABLE("Not available in Swift.")
};
enum __attribute__((enum_extensibility(open))) MLCLossType : int32_t;
typedef enum MLCLossType MLCLossType API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCLossType : int32_t {
    MLCLossTypeMeanAbsoluteError = 0,
    MLCLossTypeMeanSquaredError = 1,
    MLCLossTypeSoftmaxCrossEntropy = 2,
    MLCLossTypeSigmoidCrossEntropy = 3,
    MLCLossTypeCategoricalCrossEntropy = 4,
    MLCLossTypeHinge = 5,
    MLCLossTypeHuber = 6,
    MLCLossTypeCosineDistance = 7,
    MLCLossTypeLog = 8,
    MLCLossTypeCount NS_SWIFT_UNAVAILABLE("Not available in Swift.")
};
enum __attribute__((enum_extensibility(open))) MLCActivationType : int32_t;
typedef enum MLCActivationType MLCActivationType API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCActivationType : int32_t {
    MLCActivationTypeNone = 0,
    MLCActivationTypeReLU __attribute__((swift_name("relu"))) = 1,
    MLCActivationTypeLinear = 2,
    MLCActivationTypeSigmoid = 3,
    MLCActivationTypeHardSigmoid = 4,
    MLCActivationTypeTanh = 5,
    MLCActivationTypeAbsolute = 6,
    MLCActivationTypeSoftPlus = 7,
    MLCActivationTypeSoftSign = 8,
    MLCActivationTypeELU __attribute__((swift_name("elu"))) = 9,
    MLCActivationTypeReLUN __attribute__((swift_name("relun"))) = 10,
    MLCActivationTypeLogSigmoid = 11,
    MLCActivationTypeSELU __attribute__((swift_name("selu"))) = 12,
    MLCActivationTypeCELU __attribute__((swift_name("celu"))) = 13,
    MLCActivationTypeHardShrink = 14,
    MLCActivationTypeSoftShrink = 15,
    MLCActivationTypeTanhShrink = 16,
    MLCActivationTypeThreshold = 17,
    MLCActivationTypeGELU __attribute__((swift_name("gelu"))) = 18,
    MLCActivationTypeHardSwish __attribute__((swift_name("hardSwish"))) API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) = 19,
    MLCActivationTypeClamp API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) = 20,
    MLCActivationTypeCount NS_SWIFT_UNAVAILABLE("Not available in Swift.")
};
enum __attribute__((enum_extensibility(open))) MLCConvolutionType : int32_t;
typedef enum MLCConvolutionType MLCConvolutionType API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCConvolutionType : int32_t {
    MLCConvolutionTypeStandard = 0,
    MLCConvolutionTypeTransposed = 1,
    MLCConvolutionTypeDepthwise = 2
};
enum __attribute__((enum_extensibility(open))) MLCPaddingPolicy : int32_t;
typedef enum MLCPaddingPolicy MLCPaddingPolicy API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum __attribute__((swift_private)) MLCPaddingPolicy : int32_t {
    MLCPaddingPolicySame = 0,
    MLCPaddingPolicyValid = 1,
    MLCPaddingPolicyUsePaddingSize = 2
};
enum __attribute__((enum_extensibility(open))) MLCPaddingType : int32_t;
typedef enum MLCPaddingType MLCPaddingType API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCPaddingType : int32_t {
    MLCPaddingTypeZero = 0,
    MLCPaddingTypeReflect = 1,
    MLCPaddingTypeSymmetric = 2,
    MLCPaddingTypeConstant = 3
};
enum __attribute__((enum_extensibility(open))) MLCPoolingType : int32_t;
typedef enum MLCPoolingType MLCPoolingType API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum __attribute__((swift_private)) MLCPoolingType : int32_t {
    MLCPoolingTypeMax = 1,
    MLCPoolingTypeAverage = 2,
    MLCPoolingTypeL2Norm = 3,
    MLCPoolingTypeCount NS_SWIFT_UNAVAILABLE("Not available in Swift.")
};
enum __attribute__((enum_extensibility(open))) MLCReductionType : int32_t;
typedef enum MLCReductionType MLCReductionType API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCReductionType : int32_t {
    MLCReductionTypeNone = 0,
    MLCReductionTypeSum = 1,
    MLCReductionTypeMean = 2,
    MLCReductionTypeMax = 3,
    MLCReductionTypeMin = 4,
    MLCReductionTypeArgMax = 5,
    MLCReductionTypeArgMin = 6,
    MLCReductionTypeL1Norm API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) = 7,
    MLCReductionTypeAny API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) = 8,
    MLCReductionTypeAll API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) = 9,
    MLCReductionTypeCount NS_SWIFT_UNAVAILABLE("Not available in Swift.")
};
enum __attribute__((enum_extensibility(open))) MLCRegularizationType : int32_t;
typedef enum MLCRegularizationType MLCRegularizationType API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCRegularizationType : int32_t {
    MLCRegularizationTypeNone = 0,
    MLCRegularizationTypeL1 __attribute__((swift_name("l1"))) = 1,
    MLCRegularizationTypeL2 __attribute__((swift_name("l2"))) = 2
};
enum __attribute__((enum_extensibility(open))) MLCSampleMode : int32_t;
typedef enum MLCSampleMode MLCSampleMode API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCSampleMode : int32_t {
    MLCSampleModeNearest = 0,
    MLCSampleModeLinear = 1
};
enum __attribute__((enum_extensibility(open))) MLCSoftmaxOperation : int32_t;
typedef enum MLCSoftmaxOperation MLCSoftmaxOperation API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCSoftmaxOperation : int32_t {
    MLCSoftmaxOperationSoftmax = 0,
    MLCSoftmaxOperationLogSoftmax = 1
};
enum __attribute__((enum_extensibility(open))) MLCLSTMResultMode : uint64_t;
typedef enum MLCLSTMResultMode MLCLSTMResultMode API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4));

enum MLCLSTMResultMode : uint64_t {
    MLCLSTMResultModeOutput = 0,
    MLCLSTMResultModeOutputAndStates = 1
};
enum __attribute__((enum_extensibility(open))) MLCComparisonOperation : int32_t;
typedef enum MLCComparisonOperation MLCComparisonOperation API_DEPRECATED("No longer supported.", macos(11.3, 14.3), ios(14.5, 17.4), tvos(14.5, 17.4));

enum MLCComparisonOperation : int32_t {
    MLCComparisonOperationEqual = 0,
    MLCComparisonOperationNotEqual = 1,
    MLCComparisonOperationLess = 2,
    MLCComparisonOperationGreater = 3,
    MLCComparisonOperationLessOrEqual = 4,
    MLCComparisonOperationGreaterOrEqual = 5,
    MLCComparisonOperationLogicalAND = 6,
    MLCComparisonOperationLogicalOR = 7,
    MLCComparisonOperationLogicalNOT = 8,
    MLCComparisonOperationLogicalNAND = 9,
    MLCComparisonOperationLogicalNOR = 10,
    MLCComparisonOperationLogicalXOR = 11,
    MLCComparisonOperationCount NS_SWIFT_UNAVAILABLE("Not available in Swift.")
};
enum __attribute__((enum_extensibility(open))) MLCGradientClippingType : int32_t;
typedef enum MLCGradientClippingType MLCGradientClippingType API_DEPRECATED("No longer supported.", macos(12.0, 14.3), ios(15.0, 17.4), tvos(15.0, 17.4));

enum MLCGradientClippingType : int32_t {
    MLCGradientClippingTypeByValue = 0,
    MLCGradientClippingTypeByNorm = 1,
    MLCGradientClippingTypeByGlobalNorm = 2
};
NSString * _Nonnull MLCActivationTypeDebugDescription(MLCActivationType activationType) __attribute__((swift_name("getter:MLCActivationType.debugDescription(self:)")));
NSString * _Nonnull MLCArithmeticOperationDebugDescription(MLCArithmeticOperation operation) __attribute__((swift_name("getter:MLCArithmeticOperation.debugDescription(self:)")));
NSString * _Nonnull MLCPaddingPolicyDebugDescription(MLCPaddingPolicy paddingPolicy) __attribute__((swift_private));
NSString * _Nonnull MLCLossTypeDebugDescription(MLCLossType lossType) __attribute__((swift_name("getter:MLCLossType.debugDescription(self:)")));
NSString * _Nonnull MLCReductionTypeDebugDescription(MLCReductionType reductionType) __attribute__((swift_name("getter:MLCReductionType.debugDescription(self:)")));
NSString * _Nonnull MLCPaddingTypeDebugDescription(MLCPaddingType paddingType) __attribute__((swift_name("getter:MLCPaddingType.debugDescription(self:)")));
NSString * _Nonnull MLCConvolutionTypeDebugDescription(MLCConvolutionType convolutionType) __attribute__((swift_name("getter:MLCConvolutionType.debugDescription(self:)")));
NSString * _Nonnull MLCPoolingTypeDebugDescription(MLCPoolingType poolingType) __attribute__((swift_private));
NSString * _Nonnull MLCSoftmaxOperationDebugDescription(MLCSoftmaxOperation operation) __attribute__((swift_name("getter:MLCSoftmaxOperation.debugDescription(self:)")));
NSString * _Nonnull MLCSampleModeDebugDescription(MLCSampleMode mode) __attribute__((swift_name("getter:MLCSampleMode.debugDescription(self:)")));
NSString * _Nonnull MLCLSTMResultModeDebugDescription(MLCLSTMResultMode mode) __attribute__((swift_name("getter:MLCLSTMResultMode.debugDescription(self:)")));
NSString * _Nonnull MLCComparisonOperationDebugDescription(MLCComparisonOperation operation) __attribute__((swift_name("getter:MLCComparisonOperation.debugDescription(self:)"))) API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5));
NSString * _Nonnull MLCGradientClippingTypeDebugDescription(MLCGradientClippingType gradientClippingType) __attribute__((swift_name("getter:MLCGradientClippingType.debugDescription(self:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));

#ifdef __cplusplus
}
#endif
