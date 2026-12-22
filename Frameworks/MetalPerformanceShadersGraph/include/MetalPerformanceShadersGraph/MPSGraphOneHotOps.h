#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphOneHotOps)
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth axis:(NSUInteger)axis dataType:(MPSDataType)dataType onValue:(double)onValue offValue:(double)offValue name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth dataType:(MPSDataType)dataType onValue:(double)onValue offValue:(double)offValue name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth axis:(NSUInteger)axis dataType:(MPSDataType)dataType name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth axis:(NSUInteger)axis name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth dataType:(MPSDataType)dataType name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)oneHotWithIndicesTensor:(nonnull MPSGraphTensor *)indicesTensor depth:(NSUInteger)depth name:(NSString * _Nullable)name;
@end

#ifdef __cplusplus
}
#endif
