#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>
#import <MPSCore/MPSKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSTemporalWeighting : NSUInteger;
typedef enum MPSTemporalWeighting MPSTemporalWeighting;

enum API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) MPSTemporalWeighting : NSUInteger {
    MPSTemporalWeightingAverage = 0,
    MPSTemporalWeightingExponentialMovingAverage = 1
};

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSSVGF : MPSKernel <NSSecureCoding, NSCopying>
@property (nonatomic) float depthWeight;
@property (nonatomic) float normalWeight;
@property (nonatomic) float luminanceWeight;
@property (nonatomic) MPSTemporalWeighting temporalWeighting;
@property (nonatomic) float temporalReprojectionBlendFactor;
@property (nonatomic) float reprojectionThreshold;
@property (nonatomic) NSUInteger minimumFramesForVarianceEstimation;
@property (nonatomic) NSUInteger varianceEstimationRadius;
@property (nonatomic) float varianceEstimationSigma;
@property (nonatomic) float variancePrefilterSigma;
@property (nonatomic) NSUInteger variancePrefilterRadius;
@property (nonatomic) float bilateralFilterSigma;
@property (nonatomic) NSUInteger bilateralFilterRadius;
@property (nonatomic) NSUInteger channelCount;
@property (nonatomic) NSUInteger channelCount2;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
- (void)encodeWithCoder:(NSCoder * _Nonnull)coder;
- (void)encodeReprojectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture previousTexture:(nonnull id<MTLTexture>)previousTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture previousLuminanceMomentsTexture:(nonnull id<MTLTexture>)previousLuminanceMomentsTexture destinationLuminanceMomentsTexture:(nonnull id<MTLTexture>)destinationLuminanceMomentsTexture previousFrameCountTexture:(nonnull id<MTLTexture>)previousFrameCountTexture destinationFrameCountTexture:(nonnull id<MTLTexture>)destinationFrameCountTexture motionVectorTexture:(nullable id<MTLTexture>)motionVectorTexture depthNormalTexture:(nullable id<MTLTexture>)depthNormalTexture previousDepthNormalTexture:(nullable id<MTLTexture>)previousDepthNormalTexture;
- (void)encodeReprojectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture previousTexture:(nonnull id<MTLTexture>)previousTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture previousLuminanceMomentsTexture:(nonnull id<MTLTexture>)previousLuminanceMomentsTexture destinationLuminanceMomentsTexture:(nonnull id<MTLTexture>)destinationLuminanceMomentsTexture sourceTexture2:(nullable id<MTLTexture>)sourceTexture2 previousTexture2:(nullable id<MTLTexture>)previousTexture2 destinationTexture2:(nullable id<MTLTexture>)destinationTexture2 previousLuminanceMomentsTexture2:(nullable id<MTLTexture>)previousLuminanceMomentsTexture2 destinationLuminanceMomentsTexture2:(nullable id<MTLTexture>)destinationLuminanceMomentsTexture2 previousFrameCountTexture:(nonnull id<MTLTexture>)previousFrameCountTexture destinationFrameCountTexture:(nonnull id<MTLTexture>)destinationFrameCountTexture motionVectorTexture:(nullable id<MTLTexture>)motionVectorTexture depthNormalTexture:(nullable id<MTLTexture>)depthNormalTexture previousDepthNormalTexture:(nullable id<MTLTexture>)previousDepthNormalTexture;
- (void)encodeVarianceEstimationToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture luminanceMomentsTexture:(nonnull id<MTLTexture>)luminanceMomentsTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture frameCountTexture:(nonnull id<MTLTexture>)frameCountTexture depthNormalTexture:(nullable id<MTLTexture>)depthNormalTexture;
- (void)encodeVarianceEstimationToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture luminanceMomentsTexture:(nonnull id<MTLTexture>)luminanceMomentsTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture sourceTexture2:(nullable id<MTLTexture>)sourceTexture2 luminanceMomentsTexture2:(nullable id<MTLTexture>)luminanceMomentsTexture2 destinationTexture2:(nullable id<MTLTexture>)destinationTexture2 frameCountTexture:(nonnull id<MTLTexture>)frameCountTexture depthNormalTexture:(nullable id<MTLTexture>)depthNormalTexture;
- (void)encodeBilateralFilterToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer stepDistance:(NSUInteger)stepDistance sourceTexture:(nonnull id<MTLTexture>)sourceTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture depthNormalTexture:(nonnull id<MTLTexture>)depthNormalTexture;
- (void)encodeBilateralFilterToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer stepDistance:(NSUInteger)stepDistance sourceTexture:(nonnull id<MTLTexture>)sourceTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture sourceTexture2:(nullable id<MTLTexture>)sourceTexture2 destinationTexture2:(nullable id<MTLTexture>)destinationTexture2 depthNormalTexture:(nonnull id<MTLTexture>)depthNormalTexture;
@end

API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(13.0))
@protocol MPSSVGFTextureAllocator <NSObject>
- (nullable id<MTLTexture>)textureWithPixelFormat:(MTLPixelFormat)pixelFormat width:(NSUInteger)width height:(NSUInteger)height;
- (void)returnTexture:(nonnull id<MTLTexture>)texture;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSSVGFDefaultTextureAllocator : NSObject <MPSSVGFTextureAllocator>
@property (readonly, nonatomic) id<MTLDevice> _Nonnull device;
@property (readonly, nonatomic) NSUInteger allocatedTextureCount;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device;
- (nullable id<MTLTexture>)textureWithPixelFormat:(MTLPixelFormat)pixelFormat width:(NSUInteger)width height:(NSUInteger)height;
- (void)returnTexture:(nonnull id<MTLTexture>)texture;
- (void)reset;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSSVGFDenoiser : NSObject
@property (readonly, nonatomic) MPSSVGF * _Nonnull svgf;
@property (readonly, nonatomic) id<MPSSVGFTextureAllocator> _Nonnull textureAllocator;
@property (nonatomic) NSUInteger bilateralFilterIterations;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((swift_name("init(device:)")));
- (nonnull instancetype)initWithSVGF:(nonnull MPSSVGF *)svgf textureAllocator:(nonnull id<MPSSVGFTextureAllocator>)textureAllocator __attribute__((swift_name("init(SVGF:textureAllocator:)")));
- (void)clearTemporalHistory;
- (void)releaseTemporaryTextures;
- (id<MTLTexture> _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(id<MTLTexture> _Nonnull)sourceTexture motionVectorTexture:(id<MTLTexture> _Nullable)motionVectorTexture depthNormalTexture:(id<MTLTexture> _Nonnull)depthNormalTexture previousDepthNormalTexture:(id<MTLTexture> _Nullable)previousDepthNormalTexture __attribute__((swift_name("encode(commandBuffer:sourceTexture:motionVectorTexture:depthNormalTexture:previousDepthNormalTexture:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(id<MTLTexture> _Nonnull)sourceTexture destinationTexture:(id<MTLTexture> _Nonnull * _Nonnull)destinationTexture sourceTexture2:(id<MTLTexture> _Nullable)sourceTexture2 destinationTexture2:(id<MTLTexture> _Nonnull * _Nullable)destinationTexture2 motionVectorTexture:(id<MTLTexture> _Nullable)motionVectorTexture depthNormalTexture:(id<MTLTexture> _Nonnull)depthNormalTexture previousDepthNormalTexture:(id<MTLTexture> _Nullable)previousDepthNormalTexture __attribute__((swift_name("encode(commandBuffer:sourceTexture:destinationTexture:sourceTexture2:destinationTexture2:motionVectorTexture:depthNormalTexture:previousDepthNormalTexture:)")));
@end

#ifdef __cplusplus
}
#endif
