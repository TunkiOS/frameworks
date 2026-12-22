#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.4), macos(12.3), tvos(15.4))
@interface MPSGraph(MPSGraphLinearAlgebraOps)
- (nonnull MPSGraphTensor *)bandPartWithTensor:(nonnull MPSGraphTensor *)inputTensor numLower:(NSInteger)numLower numUpper:(NSInteger)numUpper name:(NSString * _Nullable)name __attribute__((swift_name("bandPart(_:numLower:numUpper:name:)")));
- (nonnull MPSGraphTensor *)bandPartWithTensor:(nonnull MPSGraphTensor *)inputTensor numLowerTensor:(nonnull MPSGraphTensor *)numLowerTensor numUpperTensor:(nonnull MPSGraphTensor *)numUpperTensor name:(NSString * _Nullable)name __attribute__((swift_name("bandPart(_:numLowerTensor:numUpperTensor:name:)")));
@end

#ifdef __cplusplus
}
#endif
