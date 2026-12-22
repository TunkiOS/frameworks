#pragma once
#include <os/availability.h>
#import <Metal/Metal.h>
#import <Metal/MTL4Compiler.h>

@protocol MTL4FXFrameInterpolator;
@protocol MTL4FXTemporalScaler;
@protocol MTL4FXTemporalDenoisedScaler;
@protocol MTLFXFrameInterpolator;
@protocol MTLFXTemporalScaler;
@protocol MTLFXTemporalDenoisedScaler;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(26.0), ios(26.0), tvos(27.2))
@interface MTLFXFrameInterpolatorDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) MTLPixelFormat colorTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat outputTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat depthTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat motionTextureFormat;
@property (readwrite, nonatomic, setter=setUITextureFormat:) MTLPixelFormat uiTextureFormat;
@property (retain, nonatomic, nullable) id<MTLFXFrameInterpolatableScaler> scaler;
@property (readwrite, nonatomic) NSUInteger inputWidth;
@property (readwrite, nonatomic) NSUInteger inputHeight;
@property (readwrite, nonatomic) NSUInteger outputWidth;
@property (readwrite, nonatomic) NSUInteger outputHeight;
@property (getter=isDistortionTextureEnabled, readwrite, nonatomic) BOOL distortionTextureEnabled API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) BOOL requiresPrevColorTexture API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
- (nullable id<MTLFXFrameInterpolator>)newFrameInterpolatorWithDevice:(nonnull id<MTLDevice>)device;
- (nullable id<MTL4FXFrameInterpolator>)newFrameInterpolatorWithDevice:(nonnull id<MTLDevice>)device compiler:(nonnull id<MTL4Compiler>)compiler;
+ (BOOL)supportsMetal4FX:(nonnull id<MTLDevice>)device;
+ (BOOL)supportsDevice:(nonnull id<MTLDevice>)device;
@end

API_AVAILABLE(ios(26.0), macos(26.0), tvos(27.2))
@protocol MTLFXFrameInterpolatorBase <NSObject>
@property (readonly, nonatomic) MTLTextureUsage colorTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage outputTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage depthTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage motionTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage uiTextureUsage;
@property (readonly, nonatomic) MTLPixelFormat colorTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat depthTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat motionTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat outputTextureFormat;
@property (readonly, nonatomic) NSUInteger inputWidth;
@property (readonly, nonatomic) NSUInteger inputHeight;
@property (readonly, nonatomic) NSUInteger outputWidth;
@property (readonly, nonatomic) NSUInteger outputHeight;
@property (readonly, nonatomic) MTLPixelFormat uiTextureFormat;
@property (readwrite, nonatomic) NSUInteger contentWidth API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) NSUInteger contentHeight API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) NSUInteger depthContentOffsetX API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) NSUInteger depthContentOffsetY API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) NSUInteger motionContentOffsetX API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) NSUInteger motionContentOffsetY API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) NSUInteger outputOffsetX API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) NSUInteger outputOffsetY API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) NSUInteger distortionOffsetX API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) NSUInteger distortionOffsetY API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) NSUInteger distortionWidth API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readwrite, nonatomic) NSUInteger distortionHeight API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (retain, nonatomic, nullable) id<MTLTexture> colorTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> prevColorTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> depthTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> motionTexture;
@property (nonatomic) float motionVectorScaleX;
@property (nonatomic) float motionVectorScaleY;
@property (readwrite, nonatomic) float deltaTime;
@property (readwrite, nonatomic) float nearPlane;
@property (readwrite, nonatomic) float farPlane;
@property (readwrite, nonatomic) float fieldOfView;
@property (readwrite, nonatomic) float aspectRatio;
@property (nonatomic) simd_float4x4 worldToViewMatrix API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (nonatomic) simd_float4x4 viewToClipMatrix API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (retain, nonatomic, setter=setUITexture:, nullable) id<MTLTexture> uiTexture;
@property (nonatomic) float jitterOffsetX;
@property (nonatomic) float jitterOffsetY;
@property (getter=isUITextureComposited, readwrite, nonatomic, setter=setIsUITextureComposited:) BOOL uiTextureComposited;
@property (nonatomic) BOOL shouldResetHistory;
@property (retain, nonatomic, nullable) id<MTLTexture> outputTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> distortionTexture API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (retain, nonatomic, nullable) id<MTLFence> fence;
@property (getter=isDepthReversed, readwrite, nonatomic) BOOL depthReversed;
@end

API_AVAILABLE(ios(26.0), macos(26.0), tvos(27.2))
@protocol MTLFXFrameInterpolator <MTLFXFrameInterpolatorBase>
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer;
@end

#ifdef __cplusplus
}
#endif
