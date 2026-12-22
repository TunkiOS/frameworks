#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MetalPerformanceShadersGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSGraphNonMaximumSuppressionCoordinateMode : NSUInteger;
typedef enum MPSGraphNonMaximumSuppressionCoordinateMode MPSGraphNonMaximumSuppressionCoordinateMode;

enum MPSGraphNonMaximumSuppressionCoordinateMode : NSUInteger {
    MPSGraphNonMaximumSuppressionCoordinateModeCornersHeightFirst API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("explicit"))) = 0L,
    MPSGraphNonMaximumSuppressionCoordinateModeCornersWidthFirst API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) = 1L,
    MPSGraphNonMaximumSuppressionCoordinateModeCentersHeightFirst API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) = 2L,
    MPSGraphNonMaximumSuppressionCoordinateModeCentersWidthFirst API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) = 3L
};

API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0))
@interface MPSGraph(MPSGraphNonMaximumSuppressionOps)
- (nonnull MPSGraphTensor *)nonMaximumSuppressionWithBoxesTensor:(nonnull MPSGraphTensor *)boxesTensor scoresTensor:(nonnull MPSGraphTensor *)scoresTensor IOUThreshold:(float)IOUThreshold scoreThreshold:(float)scoreThreshold perClassSuppression:(BOOL)perClassSuppression coordinateMode:(MPSGraphNonMaximumSuppressionCoordinateMode)coordinateMode name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)nonMaximumSuppressionWithBoxesTensor:(nonnull MPSGraphTensor *)boxesTensor scoresTensor:(nonnull MPSGraphTensor *)scoresTensor classIndicesTensor:(nonnull MPSGraphTensor *)classIndicesTensor IOUThreshold:(float)IOUThreshold scoreThreshold:(float)scoreThreshold perClassSuppression:(BOOL)perClassSuppression coordinateMode:(MPSGraphNonMaximumSuppressionCoordinateMode)coordinateMode name:(NSString * _Nullable)name;
@end

#ifdef __cplusplus
}
#endif
