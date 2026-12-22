// Placeholder bodies for what MetalFX declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MetalFX/MetalFX.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MetalFX: %s is not implemented\n", name);
    abort();
}


@implementation MTLFXFrameInterpolatorDescriptor
- (MTLPixelFormat)colorTextureFormat { Stop(__func__); }
- (void)setColorTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)outputTextureFormat { Stop(__func__); }
- (void)setOutputTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)depthTextureFormat { Stop(__func__); }
- (void)setDepthTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)motionTextureFormat { Stop(__func__); }
- (void)setMotionTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)uiTextureFormat { Stop(__func__); }
- (void)setUITextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (id<MTLFXFrameInterpolatableScaler>)scaler { Stop(__func__); }
- (void)setScaler:(id<MTLFXFrameInterpolatableScaler>)value { Stop(__func__); }
- (NSUInteger)inputWidth { Stop(__func__); }
- (void)setInputWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)inputHeight { Stop(__func__); }
- (void)setInputHeight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)outputWidth { Stop(__func__); }
- (void)setOutputWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)outputHeight { Stop(__func__); }
- (void)setOutputHeight:(NSUInteger)value { Stop(__func__); }
- (BOOL)isDistortionTextureEnabled { Stop(__func__); }
- (void)setDistortionTextureEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)requiresPrevColorTexture { Stop(__func__); }
- (void)setRequiresPrevColorTexture:(BOOL)value { Stop(__func__); }
- (nullable id<MTLFXFrameInterpolator>)newFrameInterpolatorWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable id<MTL4FXFrameInterpolator>)newFrameInterpolatorWithDevice:(nonnull id<MTLDevice>)device compiler:(nonnull id<MTL4Compiler>)compiler { Stop(__func__); }
+ (BOOL)supportsMetal4FX:(nonnull id<MTLDevice>)device { Stop(__func__); }
+ (BOOL)supportsDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MTLFXSpatialScalerDescriptor
- (MTLPixelFormat)colorTextureFormat { Stop(__func__); }
- (void)setColorTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)outputTextureFormat { Stop(__func__); }
- (void)setOutputTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (NSUInteger)inputWidth { Stop(__func__); }
- (void)setInputWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)inputHeight { Stop(__func__); }
- (void)setInputHeight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)outputWidth { Stop(__func__); }
- (void)setOutputWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)outputHeight { Stop(__func__); }
- (void)setOutputHeight:(NSUInteger)value { Stop(__func__); }
- (MTLFXSpatialScalerColorProcessingMode)colorProcessingMode { Stop(__func__); }
- (void)setColorProcessingMode:(MTLFXSpatialScalerColorProcessingMode)value { Stop(__func__); }
- (nullable id<MTLFXSpatialScaler>)newSpatialScalerWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable id<MTL4FXSpatialScaler>)newSpatialScalerWithDevice:(nonnull id<MTLDevice>)device compiler:(nonnull id<MTL4Compiler>)compiler { Stop(__func__); }
+ (BOOL)supportsMetal4FX:(nonnull id<MTLDevice>)device { Stop(__func__); }
+ (BOOL)supportsDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MTLFXTemporalDenoisedScalerDescriptor
- (MTLPixelFormat)colorTextureFormat { Stop(__func__); }
- (void)setColorTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)depthTextureFormat { Stop(__func__); }
- (void)setDepthTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)motionTextureFormat { Stop(__func__); }
- (void)setMotionTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)diffuseAlbedoTextureFormat { Stop(__func__); }
- (void)setDiffuseAlbedoTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)specularAlbedoTextureFormat { Stop(__func__); }
- (void)setSpecularAlbedoTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)normalTextureFormat { Stop(__func__); }
- (void)setNormalTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)roughnessTextureFormat { Stop(__func__); }
- (void)setRoughnessTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)specularHitDistanceTextureFormat { Stop(__func__); }
- (void)setSpecularHitDistanceTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)denoiseStrengthMaskTextureFormat { Stop(__func__); }
- (void)setDenoiseStrengthMaskTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)transparencyOverlayTextureFormat { Stop(__func__); }
- (void)setTransparencyOverlayTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)outputTextureFormat { Stop(__func__); }
- (void)setOutputTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (NSUInteger)inputWidth { Stop(__func__); }
- (void)setInputWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)inputHeight { Stop(__func__); }
- (void)setInputHeight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)outputWidth { Stop(__func__); }
- (void)setOutputWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)outputHeight { Stop(__func__); }
- (void)setOutputHeight:(NSUInteger)value { Stop(__func__); }
- (BOOL)requiresSynchronousInitialization { Stop(__func__); }
- (void)setRequiresSynchronousInitialization:(BOOL)value { Stop(__func__); }
- (BOOL)isAutoExposureEnabled { Stop(__func__); }
- (void)setAutoExposureEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isReactiveMaskTextureEnabled { Stop(__func__); }
- (void)setReactiveMaskTextureEnabled:(BOOL)value { Stop(__func__); }
- (MTLPixelFormat)reactiveMaskTextureFormat { Stop(__func__); }
- (void)setReactiveMaskTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (BOOL)isSpecularHitDistanceTextureEnabled { Stop(__func__); }
- (void)setSpecularHitDistanceTextureEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isDenoiseStrengthMaskTextureEnabled { Stop(__func__); }
- (void)setDenoiseStrengthMaskTextureEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isTransparencyOverlayTextureEnabled { Stop(__func__); }
- (void)setTransparencyOverlayTextureEnabled:(BOOL)value { Stop(__func__); }
- (nullable id<MTLFXTemporalDenoisedScaler>)newTemporalDenoisedScalerWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable id<MTL4FXTemporalDenoisedScaler>)newTemporalDenoisedScalerWithDevice:(nonnull id<MTLDevice>)device compiler:(nonnull id<MTL4Compiler>)compiler { Stop(__func__); }
+ (float)supportedInputContentMinScaleForDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
+ (float)supportedInputContentMaxScaleForDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
+ (BOOL)supportsMetal4FX:(nonnull id<MTLDevice>)device { Stop(__func__); }
+ (BOOL)supportsDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MTLFXTemporalScalerDescriptor
- (MTLPixelFormat)colorTextureFormat { Stop(__func__); }
- (void)setColorTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)depthTextureFormat { Stop(__func__); }
- (void)setDepthTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)motionTextureFormat { Stop(__func__); }
- (void)setMotionTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)outputTextureFormat { Stop(__func__); }
- (void)setOutputTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (NSUInteger)inputWidth { Stop(__func__); }
- (void)setInputWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)inputHeight { Stop(__func__); }
- (void)setInputHeight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)outputWidth { Stop(__func__); }
- (void)setOutputWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)outputHeight { Stop(__func__); }
- (void)setOutputHeight:(NSUInteger)value { Stop(__func__); }
- (BOOL)isAutoExposureEnabled { Stop(__func__); }
- (void)setAutoExposureEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)requiresSynchronousInitialization { Stop(__func__); }
- (void)setRequiresSynchronousInitialization:(BOOL)value { Stop(__func__); }
- (BOOL)isInputContentPropertiesEnabled { Stop(__func__); }
- (void)setInputContentPropertiesEnabled:(BOOL)value { Stop(__func__); }
- (float)inputContentMinScale { Stop(__func__); }
- (void)setInputContentMinScale:(float)value { Stop(__func__); }
- (float)inputContentMaxScale { Stop(__func__); }
- (void)setInputContentMaxScale:(float)value { Stop(__func__); }
- (BOOL)isOutputResolutionMotionVectorsEnabled { Stop(__func__); }
- (void)setOutputResolutionMotionVectorsEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isJitteredMotionVectorsEnabled { Stop(__func__); }
- (void)setJitteredMotionVectorsEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isReactiveMaskTextureEnabled { Stop(__func__); }
- (void)setReactiveMaskTextureEnabled:(BOOL)value { Stop(__func__); }
- (MTLPixelFormat)reactiveMaskTextureFormat { Stop(__func__); }
- (void)setReactiveMaskTextureFormat:(MTLPixelFormat)value { Stop(__func__); }
- (nullable id<MTLFXTemporalScaler>)newTemporalScalerWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable id<MTL4FXTemporalScaler>)newTemporalScalerWithDevice:(nonnull id<MTLDevice>)device compiler:(nonnull id<MTL4Compiler>)compiler { Stop(__func__); }
+ (float)supportedInputContentMinScaleForDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
+ (float)supportedInputContentMaxScaleForDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
+ (BOOL)supportsDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
+ (BOOL)supportsMetal4FX:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end
