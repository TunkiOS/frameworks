#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@interface MPSGraph(MPSGraphSampleGrid)
- (nonnull MPSGraphTensor *)sampleGridWithSourceTensor:(nonnull MPSGraphTensor *)source coordinateTensor:(nonnull MPSGraphTensor *)coordinates layout:(MPSGraphTensorNamedDataLayout)layout normalizeCoordinates:(BOOL)normalizeCoordinates relativeCoordinates:(BOOL)relativeCoordinates alignCorners:(BOOL)alignCorners paddingMode:(MPSGraphPaddingMode)paddingMode samplingMode:(MPSGraphResizeMode)samplingMode constantValue:(double)constantValue name:(NSString * _Nullable)name API_AVAILABLE(macos(13.1), ios(16.2), tvos(16.2));
- (nonnull MPSGraphTensor *)sampleGridWithSourceTensor:(nonnull MPSGraphTensor *)source coordinateTensor:(nonnull MPSGraphTensor *)coordinates layout:(MPSGraphTensorNamedDataLayout)layout normalizeCoordinates:(BOOL)normalizeCoordinates relativeCoordinates:(BOOL)relativeCoordinates alignCorners:(BOOL)alignCorners paddingMode:(MPSGraphPaddingMode)paddingMode nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode constantValue:(double)constantValue name:(NSString * _Nullable)name API_AVAILABLE(macos(13.1), ios(16.2), tvos(16.2));
@end

#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
int (MPSGraphTensor);
#endif

#ifdef __cplusplus
}
#endif
