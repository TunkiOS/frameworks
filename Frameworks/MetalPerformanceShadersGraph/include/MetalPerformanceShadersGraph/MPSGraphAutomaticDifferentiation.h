#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphGradientOps)
- (nonnull NSDictionary<MPSGraphTensor *,MPSGraphTensor *> *)gradientForPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor withTensors:(nonnull NSArray<MPSGraphTensor *> *)tensors name:(NSString * _Nullable)name __attribute__((swift_name("gradients(of:with:name:)")));
@end

#ifdef __cplusplus
}
#endif
