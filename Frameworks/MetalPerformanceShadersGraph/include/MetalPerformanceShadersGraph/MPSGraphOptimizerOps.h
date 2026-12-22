#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphOptimizerOps)
- (nonnull MPSGraphTensor *)stochasticGradientDescentWithLearningRateTensor:(nonnull MPSGraphTensor *)learningRateTensor valuesTensor:(nonnull MPSGraphTensor *)valuesTensor gradientTensor:(nonnull MPSGraphTensor *)gradientTensor name:(NSString * _Nullable)name __attribute__((swift_name("stochasticGradientDescent(learningRate:values:gradient:name:)")));
- (nonnull MPSGraphOperation *)applyStochasticGradientDescentWithLearningRateTensor:(nonnull MPSGraphTensor *)learningRateTensor variable:(nonnull MPSGraphVariableOp *)variable gradientTensor:(nonnull MPSGraphTensor *)gradientTensor name:(NSString * _Nullable)name __attribute__((swift_name("applyStochasticGradientDescent(learningRate:variable:gradient:name:)")));
- (nonnull NSArray<MPSGraphTensor *> *)adamWithLearningRateTensor:(nonnull MPSGraphTensor *)learningRateTensor beta1Tensor:(nonnull MPSGraphTensor *)beta1Tensor beta2Tensor:(nonnull MPSGraphTensor *)beta2Tensor epsilonTensor:(nonnull MPSGraphTensor *)epsilonTensor beta1PowerTensor:(nonnull MPSGraphTensor *)beta1PowerTensor beta2PowerTensor:(nonnull MPSGraphTensor *)beta2PowerTensor valuesTensor:(nonnull MPSGraphTensor *)valuesTensor momentumTensor:(nonnull MPSGraphTensor *)momentumTensor velocityTensor:(nonnull MPSGraphTensor *)velocityTensor maximumVelocityTensor:(MPSGraphTensor * _Nullable)maximumVelocityTensor gradientTensor:(nonnull MPSGraphTensor *)gradientTensor name:(NSString * _Nullable)name __attribute__((swift_name("adam(learningRate:beta1:beta2:epsilon:beta1Power:beta2Power:values:momentum:velocity:maximumVelocity:gradient:name:)")));
- (nonnull NSArray<MPSGraphTensor *> *)adamWithCurrentLearningRateTensor:(nonnull MPSGraphTensor *)currentLearningRateTensor beta1Tensor:(nonnull MPSGraphTensor *)beta1Tensor beta2Tensor:(nonnull MPSGraphTensor *)beta2Tensor epsilonTensor:(nonnull MPSGraphTensor *)epsilonTensor valuesTensor:(nonnull MPSGraphTensor *)valuesTensor momentumTensor:(nonnull MPSGraphTensor *)momentumTensor velocityTensor:(nonnull MPSGraphTensor *)velocityTensor maximumVelocityTensor:(MPSGraphTensor * _Nullable)maximumVelocityTensor gradientTensor:(nonnull MPSGraphTensor *)gradientTensor name:(NSString * _Nullable)name __attribute__((swift_name("adam(currentLearningRate:beta1:beta2:epsilon:values:momentum:velocity:maximumVelocity:gradient:name:)")));
@end

#ifdef __cplusplus
}
#endif
