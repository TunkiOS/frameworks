#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CoreImageDefines.h>
#include <CoreImage/CIImage.h>
#include <Foundation/Foundation.h>

/// Tells which part of an input a part of the output needs.
typedef CGRect (^CIKernelROICallback)(int, CGRect);
@class CIImage;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// A function that computes a pixel. Only the built-in blend kernels are here: source code and Metal libraries aren't compiled.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface CIKernel : NSObject {
@protected
    void *_priv;
}
/// The kernels in source code, or nil.
+ (nullable NSArray<CIKernel *> *)kernelsWithString:(nonnull NSString *)string API_DEPRECATED("No longer supported.", macos(10.4, 10.14));
/// The kernels in Metal source code, or nil and an error.
+ (nullable NSArray<CIKernel *> *)kernelsWithMetalString:(nonnull NSString *)source error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0));
/// The kernel in source code, or nil.
+ (nullable instancetype)kernelWithString:(nonnull NSString *)string API_DEPRECATED("No longer supported.", macos(10.10, 10.14));
/// A kernel of a Metal library, or nil and an error.
+ (nullable instancetype)kernelWithFunctionName:(nonnull NSString *)name fromMetalLibraryData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.13));
/// A kernel of a Metal library, or nil and an error.
+ (nullable instancetype)kernelWithFunctionName:(nonnull NSString *)name fromMetalLibraryData:(nonnull NSData *)data outputPixelFormat:(CIFormat)format error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.13));
/// The names of the kernels in a Metal library.
+ (nonnull NSArray<NSString *> *)kernelNamesFromMetalLibraryData:(nonnull NSData *)data API_AVAILABLE(macos(11.0));
/// The name of the function.
@property (readonly, atomic) NSString *name API_AVAILABLE(macos(10.4));
/// The method that tells which part of an input is needed.
- (void)setROISelector:(nonnull SEL)method API_AVAILABLE(macos(10.4));
/// The image it computes, or nil.
- (nullable CIImage *)applyWithExtent:(CGRect)extent roiCallback:(nonnull CIKernelROICallback)callback arguments:(nullable NSArray<id> *)args API_AVAILABLE(macos(10.11));
@end

/// A kernel that looks at one pixel of each input.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CIColorKernel : CIKernel
/// The kernel in source code, or nil.
+ (nullable instancetype)kernelWithString:(nonnull NSString *)string API_DEPRECATED("No longer supported.", macos(10.10, 10.14));
/// The image it computes, or nil.
- (nullable CIImage *)applyWithExtent:(CGRect)extent arguments:(nullable NSArray<id> *)args;
@end

/// A kernel that moves pixels.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CIWarpKernel : CIKernel
/// The kernel in source code, or nil.
+ (nullable instancetype)kernelWithString:(nonnull NSString *)string API_DEPRECATED("No longer supported.", macos(10.10, 10.14));
/// The image it computes, or nil.
- (nullable CIImage *)applyWithExtent:(CGRect)extent roiCallback:(nonnull CIKernelROICallback)callback inputImage:(nonnull CIImage *)image arguments:(nullable NSArray<id> *)args;
@end

/// A kernel that blends two images.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface CIBlendKernel : CIColorKernel
/// The kernel in source code, or nil.
+ (nullable instancetype)kernelWithString:(nonnull NSString *)string API_DEPRECATED("No longer supported.", macos(10.10, 10.14));
/// One image blended with another.
- (nullable CIImage *)applyWithForeground:(nonnull CIImage *)foreground background:(nonnull CIImage *)background;
/// The same, computed in a color space.
- (nullable CIImage *)applyWithForeground:(nonnull CIImage *)foreground background:(nonnull CIImage *)background colorSpace:(nonnull CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.15));
@end

/// The blend kernels that come with the framework.
@interface CIBlendKernel(BuiltIn)
/// Adds each component.
@property (readonly, strong, class) CIBlendKernel * _Nonnull componentAdd;
/// Multiplies each component.
@property (readonly, strong, class) CIBlendKernel * _Nonnull componentMultiply;
/// The smaller of each component.
@property (readonly, strong, class) CIBlendKernel * _Nonnull componentMin;
/// The greater of each component.
@property (readonly, strong, class) CIBlendKernel * _Nonnull componentMax;
/// Clear.
@property (readonly, strong, class) CIBlendKernel * _Nonnull clear;
/// The foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull source;
/// The background.
@property (readonly, strong, class) CIBlendKernel * _Nonnull destination;
/// The foreground over the background.
@property (readonly, strong, class) CIBlendKernel * _Nonnull sourceOver;
/// The background over the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull destinationOver;
/// The foreground where the background is.
@property (readonly, strong, class) CIBlendKernel * _Nonnull sourceIn;
/// The background where the foreground is.
@property (readonly, strong, class) CIBlendKernel * _Nonnull destinationIn;
/// The foreground where the background isn't.
@property (readonly, strong, class) CIBlendKernel * _Nonnull sourceOut;
/// The background where the foreground isn't.
@property (readonly, strong, class) CIBlendKernel * _Nonnull destinationOut;
/// The foreground over the background, where the background is.
@property (readonly, strong, class) CIBlendKernel * _Nonnull sourceAtop;
/// The background over the foreground, where the foreground is.
@property (readonly, strong, class) CIBlendKernel * _Nonnull destinationAtop;
/// Each where the other isn't.
@property (readonly, strong, class) CIBlendKernel * _Nonnull exclusiveOr;
/// Multiplies the colors.
@property (readonly, strong, class) CIBlendKernel * _Nonnull multiply;
/// Multiplies the inverted colors.
@property (readonly, strong, class) CIBlendKernel * _Nonnull screen;
/// Multiplies or screens, by the background.
@property (readonly, strong, class) CIBlendKernel * _Nonnull overlay;
/// The darker of each component.
@property (readonly, strong, class) CIBlendKernel * _Nonnull darken;
/// The lighter of each component.
@property (readonly, strong, class) CIBlendKernel * _Nonnull lighten;
/// Brightens the background by the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull colorDodge;
/// Darkens the background by the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull colorBurn;
/// Multiplies or screens, by the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull hardLight;
/// Darkens or lightens gently, by the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull softLight;
/// How far the colors are apart.
@property (readonly, strong, class) CIBlendKernel * _Nonnull difference;
/// The same with less contrast.
@property (readonly, strong, class) CIBlendKernel * _Nonnull exclusion;
/// The hue of the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull hue;
/// The saturation of the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull saturation;
/// The hue and saturation of the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull color;
/// The brightness of the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull luminosity;
/// The background less the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull subtract;
/// The background divided by the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull divide;
/// The sum of the colors, less 1.
@property (readonly, strong, class) CIBlendKernel * _Nonnull linearBurn;
/// The sum of the colors.
@property (readonly, strong, class) CIBlendKernel * _Nonnull linearDodge;
/// Burns or dodges, by the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull vividLight;
/// Burns or dodges by adding, by the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull linearLight;
/// Replaces colors, by the foreground.
@property (readonly, strong, class) CIBlendKernel * _Nonnull pinLight;
/// Each component as either 0 or 1.
@property (readonly, strong, class) CIBlendKernel * _Nonnull hardMix;
/// The darker of the two colors.
@property (readonly, strong, class) CIBlendKernel * _Nonnull darkerColor;
/// The lighter of the two colors.
@property (readonly, strong, class) CIBlendKernel * _Nonnull lighterColor;
@end

#endif

#ifdef __cplusplus
}
#endif
