#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphActivationOps)
- (nonnull MPSGraphTensor *)reLUWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reLUGradientWithIncomingGradient:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)sigmoidWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)sigmoidGradientWithIncomingGradient:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)softMaxWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)softMaxGradientWithIncomingGradient:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source axis:(NSInteger)axis name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)leakyReLUWithTensor:(MPSGraphTensor * _Nonnull)tensor alpha:(double)alpha name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)leakyReLUWithTensor:(MPSGraphTensor * _Nonnull)tensor alphaTensor:(MPSGraphTensor * _Nonnull)alphaTensor name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)leakyReLUGradientWithIncomingGradient:(nonnull MPSGraphTensor *)gradient sourceTensor:(MPSGraphTensor * _Nonnull)source alphaTensor:(MPSGraphTensor * _Nonnull)alphaTensor name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@end

#ifdef __cplusplus
}
#endif
