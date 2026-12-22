#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

@interface MPSGraph(MPSGraphMatrixInverseOps)
- (nonnull MPSGraphTensor *)inverseOfTensor:(nonnull MPSGraphTensor *)inputTensor name:(NSString * _Nullable)name __attribute__((swift_name("inverse(input:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
@end
