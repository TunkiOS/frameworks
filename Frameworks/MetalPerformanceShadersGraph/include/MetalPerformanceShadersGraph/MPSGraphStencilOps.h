#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0))
@interface MPSGraphStencilOpDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, nonatomic) MPSGraphReductionMode reductionMode;
@property (readwrite, copy, nonatomic) MPSShape * _Nonnull offsets;
@property (readwrite, copy, nonatomic) MPSShape * _Nonnull strides;
@property (readwrite, copy, nonatomic) MPSShape * _Nonnull dilationRates;
@property (readwrite, copy, nonatomic) MPSShape * _Nonnull explicitPadding;
@property (readwrite, nonatomic) MPSGraphPaddingMode boundaryMode;
@property (readwrite, nonatomic) MPSGraphPaddingStyle paddingStyle;
@property (readwrite, nonatomic) float paddingConstant;
+ (nullable instancetype)descriptorWithReductionMode:(MPSGraphReductionMode)reductionMode offsets:(nonnull MPSShape *)offsets strides:(nonnull MPSShape *)strides dilationRates:(nonnull MPSShape *)dilationRates explicitPadding:(nonnull MPSShape *)explicitPadding boundaryMode:(MPSGraphPaddingMode)boundaryMode paddingStyle:(MPSGraphPaddingStyle)paddingStyle paddingConstant:(float)paddingConstant;
+ (nullable instancetype)descriptorWithOffsets:(nonnull MPSShape *)offsets explicitPadding:(nonnull MPSShape *)explicitPadding;
+ (nullable instancetype)descriptorWithExplicitPadding:(nonnull MPSShape *)explicitPadding;
+ (nullable instancetype)descriptorWithPaddingStyle:(MPSGraphPaddingStyle)paddingStyle;
@end

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0))
@interface MPSGraph(MPSGraphStencilOps)
- (nonnull MPSGraphTensor *)stencilWithSourceTensor:(nonnull MPSGraphTensor *)source weightsTensor:(nonnull MPSGraphTensor *)weights descriptor:(nonnull MPSGraphStencilOpDescriptor *)descriptor name:(NSString * _Nullable)name;
@end

#ifdef __cplusplus
}
#endif
