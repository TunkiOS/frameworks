#pragma once
#include <os/availability.h>
#import <MPSImage/MPSImageKernel.h>
#import <simd/simd.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSImageGuidedFilter : MPSKernel
@property (readonly, nonatomic) NSUInteger kernelDiameter;
@property (readwrite, nonatomic) float epsilon;
@property (readwrite, nonatomic) float reconstructScale;
@property (readwrite, nonatomic) float reconstructOffset;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelDiameter:(NSUInteger)kernelDiameter __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeRegressionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture guidanceTexture:(nonnull id<MTLTexture>)guidanceTexture weightsTexture:(nullable id<MTLTexture>)weightsTexture destinationCoefficientsTexture:(nonnull id<MTLTexture>)destinationCoefficientsTexture;
- (void)encodeReconstructionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer guidanceTexture:(nonnull id<MTLTexture>)guidanceTexture coefficientsTexture:(nonnull id<MTLTexture>)coefficientsTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture;
- (void)encodeRegressionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture guidanceTexture:(nonnull id<MTLTexture>)guidanceTexture weightsTexture:(nullable id<MTLTexture>)weightsTexture destinationCoefficientsTextureA:(nonnull id<MTLTexture>)destinationCoefficientsTextureA destinationCoefficientsTextureB:(nonnull id<MTLTexture>)destinationCoefficientsTextureB __attribute__((swift_name("encodeRegression(commandBuffer:source:guidance:weights:destinationCoefficientsA:destinationCoefficientsB:)"))) API_AVAILABLE(macos(10.15.4), ios(13.2), macCatalyst(13.2), tvos(13.2));
- (void)encodeReconstructionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer guidanceTexture:(nonnull id<MTLTexture>)guidanceTexture coefficientsTextureA:(nonnull id<MTLTexture>)coefficientsTextureA coefficientsTextureB:(nonnull id<MTLTexture>)coefficientsTextureB destinationTexture:(nonnull id<MTLTexture>)destinationTexture __attribute__((swift_name("encodeReconstruction(commandBuffer:guidance:coefficientsA:coefficientsB:destination:)"))) API_AVAILABLE(macos(10.15.4), ios(13.2), macCatalyst(13.2), tvos(13.2));
@end

#ifdef __cplusplus
}
#endif
