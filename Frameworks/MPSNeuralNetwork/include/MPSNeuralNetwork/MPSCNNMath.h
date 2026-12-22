#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNArithmeticGradientState : MPSNNBinaryGradientState
- (nonnull instancetype)init __attribute__((unavailable));
@end

typedef NSArray<MPSCNNArithmeticGradientState *> MPSCNNArithmeticGradientStateBatch API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNArithmetic : MPSCNNBinaryKernel
@property (readwrite, nonatomic) float primaryScale;
@property (readwrite, nonatomic) float secondaryScale;
@property (readwrite, nonatomic) float bias;
@property (readwrite, nonatomic) NSUInteger primaryStrideInFeatureChannels;
@property (readwrite, nonatomic) NSUInteger secondaryStrideInFeatureChannels;
@property (readwrite, nonatomic) float minimumValue;
@property (readwrite, nonatomic) float maximumValue;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage destinationState:(MPSCNNArithmeticGradientState * _Nonnull)destinationState destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((swift_name("encode(commandBuffer:primaryImage:secondaryImage:destinationState:destinationImage:)")));
- (void)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer primaryImages:(MPSImageBatch * _Nonnull)primaryImages secondaryImages:(MPSImageBatch * _Nonnull)secondaryImages destinationStates:(MPSCNNArithmeticGradientStateBatch * _Nonnull)destinationStates destinationImages:(MPSImageBatch * _Nonnull)destinationImages __attribute__((swift_name("encodeBatch(commandBuffer:primaryImages:secondaryImages:destinationStates:destinationImages:)")));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNAdd : MPSCNNArithmetic
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNSubtract : MPSCNNArithmetic
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNMultiply : MPSCNNArithmetic
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNDivide : MPSCNNArithmetic
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSNNComparisonType : NSUInteger;
typedef enum MPSNNComparisonType MPSNNComparisonType;

enum MPSNNComparisonType : NSUInteger {
    MPSNNComparisonTypeEqual API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1)) __attribute__((swift_name("equal"))),
    MPSNNComparisonTypeNotEqual API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1)) __attribute__((swift_name("notEqual"))),
    MPSNNComparisonTypeLess API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1)) __attribute__((swift_name("less"))),
    MPSNNComparisonTypeLessOrEqual API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1)) __attribute__((swift_name("lessOrEqual"))),
    MPSNNComparisonTypeGreater API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1)) __attribute__((swift_name("greater"))),
    MPSNNComparisonTypeGreaterOrEqual API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1)) __attribute__((swift_name("greaterOrEqual")))
};

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNCompare : MPSCNNArithmetic
@property (readwrite, nonatomic) MPSNNComparisonType comparisonType;
@property (readwrite, nonatomic) float threshold;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNArithmeticGradient : MPSCNNGradientKernel
@property (readwrite, nonatomic) float primaryScale;
@property (readwrite, nonatomic) float secondaryScale;
@property (readwrite, nonatomic) float bias;
@property (readwrite, nonatomic) NSUInteger secondaryStrideInFeatureChannels;
@property (readwrite, nonatomic) float minimumValue;
@property (readwrite, nonatomic) float maximumValue;
@property (readonly, nonatomic) BOOL isSecondarySourceFilter;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device isSecondarySourceFilter:(BOOL)isSecondarySourceFilter __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNAddGradient : MPSCNNArithmeticGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device isSecondarySourceFilter:(BOOL)isSecondarySourceFilter __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNSubtractGradient : MPSCNNArithmeticGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device isSecondarySourceFilter:(BOOL)isSecondarySourceFilter __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNMultiplyGradient : MPSCNNArithmeticGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device isSecondarySourceFilter:(BOOL)isSecondarySourceFilter __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
