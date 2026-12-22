#pragma once
#include <os/availability.h>
#import <Metal/Metal.h>
#import <simd/simd.h>
#import <Metal/MTL4Compiler.h>

@protocol MTL4FXTemporalDenoisedScaler;
@protocol MTLFXTemporalDenoisedScaler;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(26.0), ios(18.0), tvos(27.2))
@interface MTLFXTemporalDenoisedScalerDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) MTLPixelFormat colorTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat depthTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat motionTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat diffuseAlbedoTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat specularAlbedoTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat normalTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat roughnessTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat specularHitDistanceTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat denoiseStrengthMaskTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat transparencyOverlayTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat outputTextureFormat;
@property (readwrite, nonatomic) NSUInteger inputWidth;
@property (readwrite, nonatomic) NSUInteger inputHeight;
@property (readwrite, nonatomic) NSUInteger outputWidth;
@property (readwrite, nonatomic) NSUInteger outputHeight;
@property (readwrite, nonatomic) BOOL requiresSynchronousInitialization;
@property (getter=isAutoExposureEnabled, readwrite, nonatomic) BOOL autoExposureEnabled;
@property (getter=isReactiveMaskTextureEnabled, readwrite, nonatomic) BOOL reactiveMaskTextureEnabled;
@property (readwrite, nonatomic) MTLPixelFormat reactiveMaskTextureFormat;
@property (getter=isSpecularHitDistanceTextureEnabled, readwrite, nonatomic) BOOL specularHitDistanceTextureEnabled;
@property (getter=isDenoiseStrengthMaskTextureEnabled, readwrite, nonatomic) BOOL denoiseStrengthMaskTextureEnabled;
@property (getter=isTransparencyOverlayTextureEnabled, readwrite, nonatomic) BOOL transparencyOverlayTextureEnabled;
- (nullable id<MTLFXTemporalDenoisedScaler>)newTemporalDenoisedScalerWithDevice:(nonnull id<MTLDevice>)device;
- (nullable id<MTL4FXTemporalDenoisedScaler>)newTemporalDenoisedScalerWithDevice:(nonnull id<MTLDevice>)device compiler:(nonnull id<MTL4Compiler>)compiler;
+ (float)supportedInputContentMinScaleForDevice:(nonnull id<MTLDevice>)device;
+ (float)supportedInputContentMaxScaleForDevice:(nonnull id<MTLDevice>)device;
+ (BOOL)supportsMetal4FX:(nonnull id<MTLDevice>)device;
+ (BOOL)supportsDevice:(nonnull id<MTLDevice>)device;
@end

API_AVAILABLE(ios(26.0), macos(26.0), tvos(27.2))
@protocol MTLFXTemporalDenoisedScalerBase <MTLFXFrameInterpolatableScaler>
@property (readonly, nonatomic) MTLTextureUsage colorTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage depthTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage motionTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage reactiveMaskTextureUsage API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) MTLTextureUsage reactiveTextureUsage API_DEPRECATED("No longer supported.", ios(17.4, 27.0), macos(14.4, 27.0));
@property (readonly, nonatomic) MTLTextureUsage diffuseAlbedoTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage specularAlbedoTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage normalTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage roughnessTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage specularHitDistanceTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage denoiseStrengthMaskTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage transparencyOverlayTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage outputTextureUsage;
@property (retain, nonatomic, nullable) id<MTLTexture> colorTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> depthTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> motionTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> diffuseAlbedoTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> specularAlbedoTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> normalTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> roughnessTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> specularHitDistanceTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> denoiseStrengthMaskTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> transparencyOverlayTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> outputTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> exposureTexture;
@property (nonatomic) float preExposure;
@property (retain, nonatomic, nullable) id<MTLTexture> reactiveMaskTexture;
@property (nonatomic) float jitterOffsetX;
@property (nonatomic) float jitterOffsetY;
@property (nonatomic) float motionVectorScaleX;
@property (nonatomic) float motionVectorScaleY;
@property (nonatomic) BOOL shouldResetHistory;
@property (getter=isDepthReversed, readwrite, nonatomic) BOOL depthReversed;
@property (readonly, nonatomic) MTLPixelFormat colorTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat depthTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat motionTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat diffuseAlbedoTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat specularAlbedoTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat normalTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat roughnessTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat specularHitDistanceTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat denoiseStrengthMaskTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat transparencyOverlayTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat reactiveMaskTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat outputTextureFormat;
@property (readonly, nonatomic) NSUInteger inputWidth;
@property (readonly, nonatomic) NSUInteger inputHeight;
@property (readonly, nonatomic) NSUInteger outputWidth;
@property (readonly, nonatomic) NSUInteger outputHeight;
@property (readonly, nonatomic) float inputContentMinScale;
@property (readonly, nonatomic) float inputContentMaxScale;
@property (nonatomic) simd_float4x4 worldToViewMatrix;
@property (nonatomic) simd_float4x4 viewToClipMatrix;
@property (retain, nonatomic, nullable) id<MTLFence> fence;
@end

API_AVAILABLE(ios(18.0), macos(26.0), tvos(27.2))
@protocol MTLFXTemporalDenoisedScaler <MTLFXTemporalDenoisedScalerBase>
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer;
@end

#ifdef __cplusplus
}
#endif
