#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>

@class MPSImage;
@class MPSImageDescriptor;
@class MPSState;
@class MPSKernel;
@class MPSCNNKernel;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSCNNConvolutionFlags : NSUInteger;
typedef enum MPSCNNConvolutionFlags MPSCNNConvolutionFlags;

enum MPSCNNConvolutionFlags : NSUInteger {
    MPSCNNConvolutionFlagsNone API_DEPRECATED("No longer supported.", ios(10.0, 11.0), tvos(10.0, 11.0)) API_UNAVAILABLE(macCatalyst) __attribute__((swift_name("none"))) = 0
};
enum __attribute__((enum_extensibility(open))) MPSCNNBinaryConvolutionFlags : NSUInteger;
typedef enum MPSCNNBinaryConvolutionFlags MPSCNNBinaryConvolutionFlags;

enum MPSCNNBinaryConvolutionFlags : NSUInteger {
    MPSCNNBinaryConvolutionFlagsNone API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("none"))) = 0,
    MPSCNNBinaryConvolutionFlagsUseBetaScaling API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 1 << 0
};
enum __attribute__((enum_extensibility(open))) MPSCNNBinaryConvolutionType : NSUInteger;
typedef enum MPSCNNBinaryConvolutionType MPSCNNBinaryConvolutionType;

enum MPSCNNBinaryConvolutionType : NSUInteger {
    MPSCNNBinaryConvolutionTypeBinaryWeights API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("binaryWeights"))) = 0,
    MPSCNNBinaryConvolutionTypeXNOR API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNBinaryConvolutionTypeAND API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSNNConvolutionAccumulatorPrecisionOption : NSUInteger;
typedef enum MPSNNConvolutionAccumulatorPrecisionOption MPSNNConvolutionAccumulatorPrecisionOption;

enum MPSNNConvolutionAccumulatorPrecisionOption : NSUInteger {
    MPSNNConvolutionAccumulatorPrecisionOptionHalf API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("half"))) = 0U,
    MPSNNConvolutionAccumulatorPrecisionOptionFloat API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("float"))) = 1U << 0
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSNNTrainingStyle : NSUInteger;
typedef enum MPSNNTrainingStyle MPSNNTrainingStyle;

enum MPSNNTrainingStyle : NSUInteger {
    MPSNNTrainingStyleUpdateDeviceNone API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("UpdateDeviceNone"))) = 0,
    MPSNNTrainingStyleUpdateDeviceCPU API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) = 1,
    MPSNNTrainingStyleUpdateDeviceGPU API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) = 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSCNNBatchNormalizationFlags : NSUInteger;
typedef enum MPSCNNBatchNormalizationFlags MPSCNNBatchNormalizationFlags;

enum MPSCNNBatchNormalizationFlags : NSUInteger {
    MPSCNNBatchNormalizationFlagsDefault API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("Default"))) = 0,
    MPSCNNBatchNormalizationFlagsCalculateStatisticsAutomatic API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("CalculateStatisticsAutomatic"))) = MPSCNNBatchNormalizationFlagsDefault,
    MPSCNNBatchNormalizationFlagsCalculateStatisticsAlways API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) = 1,
    MPSCNNBatchNormalizationFlagsCalculateStatisticsNever API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) = 2,
    MPSCNNBatchNormalizationFlagsCalculateStatisticsMask API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) = 3
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSNNPaddingMethod : NSUInteger;
typedef enum MPSNNPaddingMethod MPSNNPaddingMethod;

enum MPSNNPaddingMethod : NSUInteger {
    MPSNNPaddingMethodAlignCentered API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("centered"))) = 0,
    MPSNNPaddingMethodAlignTopLeft API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 1,
    MPSNNPaddingMethodAlignBottomRight API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 2,
    MPSNNPaddingMethodAlign_reserved API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 3,
    MPSNNPaddingMethodAlignMask = MPSNNPaddingMethodAlign_reserved,
    MPSNNPaddingMethodAddRemainderToTopLeft API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("topLeft"))) = 0UL << 2,
    MPSNNPaddingMethodAddRemainderToTopRight API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 1UL << 2,
    MPSNNPaddingMethodAddRemainderToBottomLeft API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 2UL << 2,
    MPSNNPaddingMethodAddRemainderToBottomRight API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 3UL << 2,
    MPSNNPaddingMethodAddRemainderToMask = MPSNNPaddingMethodAddRemainderToBottomRight,
    MPSNNPaddingMethodSizeValidOnly API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("validOnly"))) = 0,
    MPSNNPaddingMethodSizeSame API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 1UL << 4,
    MPSNNPaddingMethodSizeFull API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 2UL << 4,
    MPSNNPaddingMethodSize_reserved API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 3UL << 4,
    MPSNNPaddingMethodCustomWhitelistForNodeFusion API_DEPRECATED("No longer supported.", macos(10.14, 12.0), ios(12.0, 15.0), macCatalyst(13.0, 15.0), tvos(12.0, 15.0)) = (1UL << 13),
    MPSNNPaddingMethodCustomAllowForNodeFusion API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(15.0)) = (1UL << 13),
    MPSNNPaddingMethodCustom API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = (1UL << 14),
    MPSNNPaddingMethodSizeMask API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 2032,
    MPSNNPaddingMethodExcludeEdges API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = (1UL << 15)
};

@protocol MPSNNPadding <NSObject, NSSecureCoding>
- (MPSNNPaddingMethod)paddingMethod;
@optional
- (NSString * _Nonnull)label;
- (MPSImageDescriptor * _Nonnull)destinationImageDescriptorForSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates forKernel:(MPSKernel * _Nonnull)kernel suggestedDescriptor:(MPSImageDescriptor * _Nonnull)inDescriptor;
- (instancetype _Nullable)inverse API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNDefaultPadding : NSObject <MPSNNPadding>
+ (instancetype _Nonnull)paddingWithMethod:(MPSNNPaddingMethod)method;
+ (instancetype _Nonnull)paddingForTensorflowAveragePooling API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
+ (instancetype _Nonnull)paddingForTensorflowAveragePoolingValidOnly API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (NSString * _Nonnull)label;
@end

@protocol MPSImageSizeEncodingState <NSObject>
@property (readonly, nonatomic) NSUInteger sourceWidth;
@property (readonly, nonatomic) NSUInteger sourceHeight;
@end

#ifdef __cplusplus
}
#endif
