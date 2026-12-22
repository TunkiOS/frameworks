#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MetalPerformanceShadersGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphNormalizationOps)
- (nonnull MPSGraphTensor *)meanOfTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)varianceOfTensor:(nonnull MPSGraphTensor *)tensor meanTensor:(nonnull MPSGraphTensor *)meanTensor axes:(nonnull NSArray<NSNumber *> *)axes name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)varianceOfTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)normalizationWithTensor:(nonnull MPSGraphTensor *)tensor meanTensor:(nonnull MPSGraphTensor *)mean varianceTensor:(nonnull MPSGraphTensor *)variance gammaTensor:(MPSGraphTensor * _Nullable)gamma betaTensor:(MPSGraphTensor * _Nullable)beta epsilon:(float)epsilon name:(NSString * _Nullable)name __attribute__((swift_name("normalize(_:mean:variance:gamma:beta:epsilon:name:)")));
- (nonnull MPSGraphTensor *)normalizationGammaGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)sourceTensor meanTensor:(nonnull MPSGraphTensor *)meanTensor varianceTensor:(nonnull MPSGraphTensor *)varianceTensor reductionAxes:(nonnull NSArray<NSNumber *> *)axes epsilon:(float)epsilon name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)normalizationBetaGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)sourceTensor reductionAxes:(nonnull NSArray<NSNumber *> *)axes name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)normalizationGradientWithIncomingGradientTensor:(nonnull MPSGraphTensor *)incomingGradientTensor sourceTensor:(nonnull MPSGraphTensor *)sourceTensor meanTensor:(nonnull MPSGraphTensor *)meanTensor varianceTensor:(nonnull MPSGraphTensor *)varianceTensor gammaTensor:(MPSGraphTensor * _Nullable)gamma gammaGradientTensor:(MPSGraphTensor * _Nullable)gammaGradient betaGradientTensor:(MPSGraphTensor * _Nullable)betaGradient reductionAxes:(nonnull NSArray<NSNumber *> *)axes epsilon:(float)epsilon name:(NSString * _Nullable)name;
@end

#ifdef __cplusplus
}
#endif
