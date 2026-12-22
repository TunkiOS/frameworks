#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphReductionOps)
- (nonnull MPSGraphTensor *)reductionSumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionSumWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionMaximumPropagateNaNWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionMaximumPropagateNaNWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionMinimumPropagateNaNWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionMinimumPropagateNaNWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionProductWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionProductWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reductionArgMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)reductionArgMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)reductionAndWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name API_AVAILABLE(macos(12.2), ios(15.3), macCatalyst(15.3), tvos(15.3));
- (nonnull MPSGraphTensor *)reductionAndWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name API_AVAILABLE(macos(12.2), ios(15.3), macCatalyst(15.3), tvos(15.3));
- (nonnull MPSGraphTensor *)reductionOrWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name API_AVAILABLE(macos(12.2), ios(15.3), macCatalyst(15.3), tvos(15.3));
- (nonnull MPSGraphTensor *)reductionOrWithTensor:(nonnull MPSGraphTensor *)tensor axes:(NSArray<NSNumber *> * _Nullable)axes name:(NSString * _Nullable)name API_AVAILABLE(macos(12.2), ios(15.3), macCatalyst(15.3), tvos(15.3));
@end

#ifdef __cplusplus
}
#endif
