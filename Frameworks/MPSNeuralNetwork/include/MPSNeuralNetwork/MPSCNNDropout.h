#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNDropoutGradientState : MPSNNGradientState
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull NSData *)maskData;
@end

typedef NSArray<MPSCNNDropoutGradientState *> MPSCNNDropoutGradientStateBatch API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNDropout : MPSCNNKernel
@property (readonly, nonatomic) float keepProbability;
@property (readonly, nonatomic) NSUInteger seed;
@property (readonly, nonatomic) MTLSize maskStrideInPixels;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels __attribute__((objc_designated_initializer));
- (MPSCNNDropoutGradientState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage;
- (MPSCNNDropoutGradientState * _Nullable)resultStateBatchForSourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage;
- (MPSCNNDropoutGradientState * _Nullable)temporaryResultStateForCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage;
- (MPSCNNDropoutGradientStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNDropoutGradient : MPSCNNGradientKernel
@property (readonly, nonatomic) float keepProbability;
@property (readonly, nonatomic) NSUInteger seed;
@property (readonly, nonatomic) MTLSize maskStrideInPixels;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
