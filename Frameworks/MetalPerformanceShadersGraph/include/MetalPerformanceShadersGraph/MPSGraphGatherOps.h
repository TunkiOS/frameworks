#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(GatherNDOps)
- (nonnull MPSGraphTensor *)gatherNDWithUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor batchDimensions:(NSUInteger)batchDimensions name:(NSString * _Nullable)name;
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(GatherOps)
- (nonnull MPSGraphTensor *)gatherWithUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor axis:(NSUInteger)axis batchDimensions:(NSUInteger)batchDimensions name:(NSString * _Nullable)name;
@end

@interface MPSGraph(MPSGraphGatherAlongAxisOps)
- (nonnull MPSGraphTensor *)gatherAlongAxis:(NSInteger)axis withUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor name:(NSString * _Nullable)name __attribute__((swift_name("gatherAlongAxis(_:updates:indices:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull MPSGraphTensor *)gatherAlongAxisTensor:(nonnull MPSGraphTensor *)axisTensor withUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor name:(NSString * _Nullable)name __attribute__((swift_name("gatherAlongAxisTensor(_:updates:indices:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
@end

#else
int (MPSGraphTensor);
#endif

#ifdef __cplusplus
}
#endif
