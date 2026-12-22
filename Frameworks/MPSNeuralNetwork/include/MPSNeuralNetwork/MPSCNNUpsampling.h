#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNUpsampling : MPSCNNKernel
@property (readonly, nonatomic) double scaleFactorX;
@property (readonly, nonatomic) double scaleFactorY;
@property (readonly, nonatomic) BOOL alignCorners;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNUpsamplingNearest : MPSCNNUpsampling
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNUpsamplingBilinear : MPSCNNUpsampling
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY alignCorners:(BOOL)alignCorners __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNUpsamplingGradient : MPSCNNGradientKernel
@property (readonly, nonatomic) double scaleFactorX;
@property (readonly, nonatomic) double scaleFactorY;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNUpsamplingNearestGradient : MPSCNNUpsamplingGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNUpsamplingBilinearGradient : MPSCNNUpsamplingGradient
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
