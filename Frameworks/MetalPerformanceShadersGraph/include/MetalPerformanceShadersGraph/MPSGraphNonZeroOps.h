#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(NonZeroOps)
- (nonnull MPSGraphTensor *)nonZeroIndicesOfTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name __attribute__((swift_name("nonZeroIndices(_:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
