#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNReshape : MPSCNNKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(id<MTLDevice> _Nonnull)device __attribute__((objc_designated_initializer));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage reshapedWidth:(NSUInteger)reshapedWidth reshapedHeight:(NSUInteger)reshapedHeight reshapedFeatureChannels:(NSUInteger)reshapedFeatureChannels API_AVAILABLE(macos(11.0), ios(14.0), macCatalyst(14.0), tvos(14.0)) __attribute__((swift_name("encode(commandBuffer:sourceImage:reshapedWidth:reshapedHeight:reshapedFeatureChannels:)")));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage destinationState:(MPSState * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary reshapedWidth:(NSUInteger)reshapedWidth reshapedHeight:(NSUInteger)reshapedHeight reshapedFeatureChannels:(NSUInteger)reshapedFeatureChannels API_AVAILABLE(macos(11.0), ios(14.0), macCatalyst(14.0), tvos(14.0)) __attribute__((swift_name("encode(commandBuffer:sourceImage:destinationState:destinationStateIsTemporary:reshapedWidth:reshapedHeight:reshapedFeatureChannels:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages reshapedWidth:(NSUInteger)reshapedWidth reshapedHeight:(NSUInteger)reshapedHeight reshapedFeatureChannels:(NSUInteger)reshapedFeatureChannels API_AVAILABLE(macos(11.0), ios(14.0), macCatalyst(14.0), tvos(14.0)) __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:reshapedWidth:reshapedHeight:reshapedFeatureChannels:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages destinationStates:(MPSStateBatch * _Nullable * _Nonnull)outStates destinationStateIsTemporary:(BOOL)isTemporary reshapedWidth:(NSUInteger)reshapedWidth reshapedHeight:(NSUInteger)reshapedHeight reshapedFeatureChannels:(NSUInteger)reshapedFeatureChannels API_AVAILABLE(macos(11.0), ios(14.0), macCatalyst(14.0), tvos(14.0)) __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:destinationStates:destinationStateIsTemporary:reshapedWidth:reshapedHeight:reshapedFeatureChannels:)")));
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReshapeGradient : MPSCNNGradientKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNPad : MPSCNNKernel
@property (readwrite, nonatomic) MPSImageCoordinate paddingSizeBefore;
@property (readwrite, nonatomic) MPSImageCoordinate paddingSizeAfter;
@property (readwrite, nonatomic) float fillValue;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device paddingSizeBefore:(MPSImageCoordinate)paddingSizeBefore paddingSizeAfter:(MPSImageCoordinate)paddingSizeAfter;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device paddingSizeBefore:(MPSImageCoordinate)paddingSizeBefore paddingSizeAfter:(MPSImageCoordinate)paddingSizeAfter fillValueArray:(NSData * _Nullable)fillValueArray __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(id<MTLDevice> _Nonnull)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNPadGradient : MPSCNNGradientKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
