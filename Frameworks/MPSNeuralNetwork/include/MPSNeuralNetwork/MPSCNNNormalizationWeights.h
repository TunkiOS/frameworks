#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNNormalizationGammaAndBetaState : MPSState
@property (readonly, nonatomic) id<MTLBuffer> _Nonnull gamma;
@property (readonly, nonatomic) id<MTLBuffer> _Nonnull beta;
- (nonnull instancetype)initWithGamma:(id<MTLBuffer> _Nonnull)gamma beta:(id<MTLBuffer> _Nonnull)beta;
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer numberOfFeatureChannels:(NSUInteger)numberOfFeatureChannels;
@end

#ifdef __cplusplus
}
#endif
