#pragma once
#include <os/availability.h>
#import <Metal/Metal.h>
#import <Metal/MTL4Compiler.h>

@protocol MTL4FXTemporalScaler;
@protocol MTLFXTemporalScaler;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(16.0), tvos(27.2))
@interface MTLFXTemporalScalerDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) MTLPixelFormat colorTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat depthTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat motionTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat outputTextureFormat;
@property (readwrite, nonatomic) NSUInteger inputWidth;
@property (readwrite, nonatomic) NSUInteger inputHeight;
@property (readwrite, nonatomic) NSUInteger outputWidth;
@property (readwrite, nonatomic) NSUInteger outputHeight;
@property (getter=isAutoExposureEnabled, readwrite, nonatomic) BOOL autoExposureEnabled;
@property (readwrite, nonatomic) BOOL requiresSynchronousInitialization;
@property (getter=isInputContentPropertiesEnabled, readwrite, nonatomic) BOOL inputContentPropertiesEnabled;
@property (readwrite, nonatomic) float inputContentMinScale;
@property (readwrite, nonatomic) float inputContentMaxScale;
@property (getter=isOutputResolutionMotionVectorsEnabled, readwrite, nonatomic) BOOL outputResolutionMotionVectorsEnabled API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (getter=isJitteredMotionVectorsEnabled, readwrite, nonatomic) BOOL jitteredMotionVectorsEnabled API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (getter=isReactiveMaskTextureEnabled, readwrite, nonatomic) BOOL reactiveMaskTextureEnabled API_AVAILABLE(ios(17.4), macos(14.4), tvos(27.2));
@property (readwrite, nonatomic) MTLPixelFormat reactiveMaskTextureFormat API_AVAILABLE(ios(17.4), macos(14.4), tvos(27.2));
- (nullable id<MTLFXTemporalScaler>)newTemporalScalerWithDevice:(nonnull id<MTLDevice>)device;
- (nullable id<MTL4FXTemporalScaler>)newTemporalScalerWithDevice:(nonnull id<MTLDevice>)device compiler:(nonnull id<MTL4Compiler>)compiler API_AVAILABLE(macos(26.0), ios(26.0), tvos(27.2));
+ (float)supportedInputContentMinScaleForDevice:(nonnull id<MTLDevice>)device API_AVAILABLE(macos(14.0), ios(17.0), tvos(27.2));
+ (float)supportedInputContentMaxScaleForDevice:(nonnull id<MTLDevice>)device API_AVAILABLE(macos(14.0), ios(17.0), tvos(27.2));
+ (BOOL)supportsDevice:(nonnull id<MTLDevice>)device;
+ (BOOL)supportsMetal4FX:(nonnull id<MTLDevice>)device API_AVAILABLE(macos(26.0), ios(26.0), tvos(27.2));
@end

API_AVAILABLE(tvos(27.2))
@protocol MTLFXFrameInterpolatableScaler <NSObject>
@end

API_AVAILABLE(tvos(27.2))
@protocol MTLFXTemporalScalerBase <MTLFXFrameInterpolatableScaler>
@property (readonly, nonatomic) MTLTextureUsage colorTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage depthTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage motionTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage reactiveMaskTextureUsage API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) MTLTextureUsage reactiveTextureUsage API_DEPRECATED("No longer supported.", ios(17.4, 27.0), macos(14.4, 27.0));
@property (readonly, nonatomic) MTLTextureUsage outputTextureUsage;
@property (nonatomic) NSUInteger inputContentWidth;
@property (nonatomic) NSUInteger inputContentHeight;
@property (nonatomic) NSUInteger colorContentOffsetX API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (nonatomic) NSUInteger colorContentOffsetY API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (nonatomic) NSUInteger depthContentOffsetX API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (nonatomic) NSUInteger depthContentOffsetY API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (nonatomic) NSUInteger motionContentOffsetX API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (nonatomic) NSUInteger motionContentOffsetY API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (nonatomic) NSUInteger reactiveMaskContentOffsetX API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (nonatomic) NSUInteger reactiveMaskContentOffsetY API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (nonatomic) NSUInteger outputOffsetX API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (nonatomic) NSUInteger outputOffsetY API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.2)) API_UNAVAILABLE(visionos);
@property (retain, nonatomic, nullable) id<MTLTexture> colorTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> depthTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> motionTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> outputTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> exposureTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> reactiveMaskTexture;
@property (nonatomic) float preExposure;
@property (nonatomic) float jitterOffsetX;
@property (nonatomic) float jitterOffsetY;
@property (nonatomic) float motionVectorScaleX;
@property (nonatomic) float motionVectorScaleY;
@property (nonatomic) BOOL reset;
@property (getter=isDepthReversed, readwrite, nonatomic) BOOL depthReversed;
@property (readonly, nonatomic) MTLPixelFormat colorTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat depthTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat motionTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat reactiveMaskTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat outputTextureFormat;
@property (readonly, nonatomic) NSUInteger inputWidth;
@property (readonly, nonatomic) NSUInteger inputHeight;
@property (readonly, nonatomic) NSUInteger outputWidth;
@property (readonly, nonatomic) NSUInteger outputHeight;
@property (readonly, nonatomic) float inputContentMinScale;
@property (readonly, nonatomic) float inputContentMaxScale;
@property (retain, nonatomic, nullable) id<MTLFence> fence;
@end

API_AVAILABLE(ios(16.0), macos(13.0), tvos(27.2))
@protocol MTLFXTemporalScaler <MTLFXTemporalScalerBase>
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer;
@end

#ifdef __cplusplus
}
#endif
