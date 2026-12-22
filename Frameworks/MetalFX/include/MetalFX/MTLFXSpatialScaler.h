#pragma once
#include <os/availability.h>
#import <Metal/Metal.h>
#import <Metal/MTL4Compiler.h>

@protocol MTL4FXTemporalScaler;
@protocol MTL4FXSpatialScaler;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLFXSpatialScalerColorProcessingMode : NSInteger;
typedef enum MTLFXSpatialScalerColorProcessingMode MTLFXSpatialScalerColorProcessingMode;

enum API_AVAILABLE(macos(13.0), ios(16.0), tvos(27.2)) MTLFXSpatialScalerColorProcessingMode : NSInteger {
    MTLFXSpatialScalerColorProcessingModePerceptual __attribute__((swift_name("perceptual"))) = 0,
    MTLFXSpatialScalerColorProcessingModeLinear __attribute__((swift_name("linear"))) = 1,
    MTLFXSpatialScalerColorProcessingModeHDR __attribute__((swift_name("hdr"))) = 2
};
@protocol MTLFXSpatialScaler;

API_AVAILABLE(macos(13.0), ios(16.0), tvos(27.2))
@interface MTLFXSpatialScalerDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) MTLPixelFormat colorTextureFormat;
@property (readwrite, nonatomic) MTLPixelFormat outputTextureFormat;
@property (readwrite, nonatomic) NSUInteger inputWidth;
@property (readwrite, nonatomic) NSUInteger inputHeight;
@property (readwrite, nonatomic) NSUInteger outputWidth;
@property (readwrite, nonatomic) NSUInteger outputHeight;
@property (readwrite, nonatomic) MTLFXSpatialScalerColorProcessingMode colorProcessingMode;
- (nullable id<MTLFXSpatialScaler>)newSpatialScalerWithDevice:(nonnull id<MTLDevice>)device;
- (nullable id<MTL4FXSpatialScaler>)newSpatialScalerWithDevice:(nonnull id<MTLDevice>)device compiler:(nonnull id<MTL4Compiler>)compiler API_AVAILABLE(macos(26.0), ios(26.0), tvos(27.2));
+ (BOOL)supportsMetal4FX:(nonnull id<MTLDevice>)device API_AVAILABLE(macos(26.0), ios(26.0), tvos(27.2));
+ (BOOL)supportsDevice:(nonnull id<MTLDevice>)device;
@end

API_AVAILABLE(tvos(27.2))
@protocol MTLFXSpatialScalerBase <NSObject>
@property (readonly, nonatomic) MTLTextureUsage colorTextureUsage;
@property (readonly, nonatomic) MTLTextureUsage outputTextureUsage;
@property (nonatomic) NSUInteger inputContentWidth;
@property (nonatomic) NSUInteger inputContentHeight;
@property (retain, nonatomic, nullable) id<MTLTexture> colorTexture;
@property (retain, nonatomic, nullable) id<MTLTexture> outputTexture;
@property (readonly, nonatomic) MTLPixelFormat colorTextureFormat;
@property (readonly, nonatomic) MTLPixelFormat outputTextureFormat;
@property (readonly, nonatomic) NSUInteger inputWidth;
@property (readonly, nonatomic) NSUInteger inputHeight;
@property (readonly, nonatomic) NSUInteger outputWidth;
@property (readonly, nonatomic) NSUInteger outputHeight;
@property (readonly, nonatomic) MTLFXSpatialScalerColorProcessingMode colorProcessingMode;
@property (retain, nonatomic, nullable) id<MTLFence> fence;
@end

API_AVAILABLE(ios(16.0), macos(13.0), tvos(27.2))
@protocol MTLFXSpatialScaler <MTLFXSpatialScalerBase>
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer;
@end

#ifdef __cplusplus
}
#endif
