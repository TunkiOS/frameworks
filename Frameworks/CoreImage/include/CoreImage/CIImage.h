#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#include <CoreImage/CoreImageDefines.h>
#include <CoreVideo/CoreVideo.h>
#include <ImageIO/ImageIO.h>
#include <IOSurface/IOSurface.h>

@class CIContext;
@class CIFilterShape;
@class CIColor;
@class CIFilter;
@class AVDepthData;
@class AVPortraitEffectsMatte;
@class AVSemanticSegmentationMatte;
@protocol MTLTexture;
@class CIImage;
/// How the pixels of an image are stored.
typedef int CIFormat __attribute__((swift_wrapper(enum)));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
/// ARGB, 8 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatARGB8 API_AVAILABLE(macos(10.4));
/// BGRA, 8 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatBGRA8;
/// RGBA, 8 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRGBA8;
/// RGBX, 8 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRGBX8;
/// ABGR, 8 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatABGR8 API_AVAILABLE(macos(10.11));
/// RGBA, as half floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRGBAh API_AVAILABLE(macos(10.4));
/// RGBA, 16 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRGBA16 API_AVAILABLE(macos(10.4));
/// RGBA, as floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRGBAf API_AVAILABLE(macos(10.4));
/// RGBX, 16 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRGBX16 API_AVAILABLE(macos(11.0));
/// RGBX, as half floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRGBXh API_AVAILABLE(macos(14.0));
/// RGBX, as floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRGBXf API_AVAILABLE(macos(14.0));
/// Red, green and blue of 10 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRGB10 API_AVAILABLE(macos(14.0));
/// A, 8 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatA8 API_AVAILABLE(macos(10.11));
/// A, 16 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatA16 API_AVAILABLE(macos(10.11));
/// A, as half floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatAh API_AVAILABLE(macos(10.11));
/// A, as floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatAf API_AVAILABLE(macos(10.11));
/// R, 8 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatR8 API_AVAILABLE(macos(10.11));
/// R, 16 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatR16 API_AVAILABLE(macos(10.11));
/// R, as half floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRh API_AVAILABLE(macos(10.11));
/// R, as floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRf API_AVAILABLE(macos(10.11));
/// RG, 8 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRG8 API_AVAILABLE(macos(10.11));
/// RG, 16 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRG16 API_AVAILABLE(macos(10.11));
/// RG, as half floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRGh API_AVAILABLE(macos(10.11));
/// RG, as floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatRGf API_AVAILABLE(macos(10.11));
/// L, 8 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatL8 API_AVAILABLE(macos(10.12));
/// L, 16 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatL16 API_AVAILABLE(macos(10.12));
/// L, as half floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatLh API_AVAILABLE(macos(10.12));
/// L, as floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatLf API_AVAILABLE(macos(10.12));
/// LA, 8 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatLA8 API_AVAILABLE(macos(10.12));
/// LA, 16 bits each.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatLA16 API_AVAILABLE(macos(10.12));
/// LA, as half floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatLAh API_AVAILABLE(macos(10.12));
/// LA, as floats.
__attribute__((visibility("default"))) extern const CIFormat kCIFormatLAf API_AVAILABLE(macos(10.12));
/// The key of an option for making an image.
typedef NSString *CIImageOption __attribute__((swift_wrapper(enum)));
/// The color space of the pixels, or NSNull for none.
__attribute__((visibility("default"))) extern const CIImageOption _Nonnull kCIImageColorSpace;
/// Whether a pixel buffer is cut to its clean part.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageApplyCleanAperture API_AVAILABLE(macos(26.0));
/// Whether what is brighter than white is made darker.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageToneMapHDRtoSDR API_AVAILABLE(macos(11.0));
/// Whether the gain map is used.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageExpandToHDR API_AVAILABLE(macos(14.0));
/// How much brighter than white it gets.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageContentHeadroom API_AVAILABLE(macos(15.0));
/// How bright it is on average.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageContentAverageLightLevel API_AVAILABLE(macos(26.0));
/// Whether pixels stay sharp when the image is enlarged.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageNearestSampling API_AVAILABLE(macos(10.13));
/// Whether the pixels are decoded at once.
__attribute__((visibility("default"))) extern const CIImageOption _Nonnull kCIImageCacheImmediately;
/// The properties of the image.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageProperties API_AVAILABLE(macos(10.8));
/// Whether it is turned as its properties say.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageApplyOrientationProperty API_AVAILABLE(macos(10.13));
/// The target of an OpenGL texture.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageTextureTarget API_DEPRECATED("No longer supported.", macos(10.9, 10.14));
/// The format of an OpenGL texture.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageTextureFormat API_DEPRECATED("No longer supported.", macos(10.9, 10.14));
/// How much smaller than the file it may be.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageSubsampleFactor API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// The type that a file probably has.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageTypeIdentifierHint API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// Whether hardware may decode it.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageUseHardwareAcceleration API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// Whether to take the depth instead.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageAuxiliaryDepth API_AVAILABLE(macos(10.13));
/// Whether to take the disparity instead.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageAuxiliaryDisparity API_AVAILABLE(macos(10.13));
/// Whether to take the person's matte instead.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageAuxiliaryPortraitEffectsMatte API_AVAILABLE(macos(10.14));
/// Whether to take the skin matte instead.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageAuxiliarySemanticSegmentationSkinMatte API_AVAILABLE(macos(10.15));
/// Whether to take the hair matte instead.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageAuxiliarySemanticSegmentationHairMatte API_AVAILABLE(macos(10.15));
/// Whether to take the teeth matte instead.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageAuxiliarySemanticSegmentationTeethMatte API_AVAILABLE(macos(10.15));
/// Whether to take the glasses matte instead.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageAuxiliarySemanticSegmentationGlassesMatte API_AVAILABLE(macos(11.0));
/// Whether to take the sky matte instead.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageAuxiliarySemanticSegmentationSkyMatte API_AVAILABLE(macos(11.1));
/// Whether to take the gain map instead.
__attribute__((visibility("default"))) extern const CIImageOption kCIImageAuxiliaryHDRGainMap API_AVAILABLE(macos(11.0));

/// A recipe for an image, whose pixels are computed when a context draws it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface CIImage : NSObject <NSSecureCoding, NSCopying> {
@protected
    void *_state;
    void *_priv;
}
/// A new image of a Core Graphics image.
+ (nonnull CIImage *)imageWithCGImage:(nonnull CGImageRef)image;
/// A new image of a Core Graphics image, with options.
+ (nonnull CIImage *)imageWithCGImage:(nonnull CGImageRef)image options:(nullable NSDictionary<CIImageOption,id> *)options;
/// A new image of one of the images in a source.
+ (nonnull CIImage *)imageWithCGImageSource:(nonnull CGImageSourceRef)source index:(size_t)index options:(nullable NSDictionary<CIImageOption,id> *)dict API_AVAILABLE(macos(10.15));
/// A new image of a layer's content.
+ (nonnull CIImage *)imageWithCGLayer:(nonnull CGLayerRef)layer API_DEPRECATED("No longer supported.", macos(10.4, 10.11));
/// A new image of a layer's content.
+ (nonnull CIImage *)imageWithCGLayer:(nonnull CGLayerRef)layer options:(nullable NSDictionary<CIImageOption,id> *)options API_DEPRECATED("No longer supported.", macos(10.4, 10.11));
/// A new image of pixels in memory, the top row first.
+ (nonnull CIImage *)imageWithBitmapData:(nonnull NSData *)data bytesPerRow:(size_t)bytesPerRow size:(CGSize)size format:(CIFormat)format colorSpace:(nullable CGColorSpaceRef)colorSpace;
/// A new image of an OpenGL texture. OpenGL isn't read, so it is empty.
+ (nonnull CIImage *)imageWithTexture:(unsigned int)name size:(CGSize)size flipped:(BOOL)flipped colorSpace:(nullable CGColorSpaceRef)colorSpace API_DEPRECATED("No longer supported.", macos(10.4, 10.14));
/// A new image of an OpenGL texture. OpenGL isn't read, so it is empty.
+ (nonnull CIImage *)imageWithTexture:(unsigned int)name size:(CGSize)size flipped:(BOOL)flipped options:(nullable NSDictionary<CIImageOption,id> *)options API_DEPRECATED("No longer supported.", macos(10.9, 10.14));
/// A new image of a Metal texture, whose first row is the lowest.
+ (nullable CIImage *)imageWithMTLTexture:(nonnull id<MTLTexture>)texture options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.11));
/// A new image of a file, or nil.
+ (nullable CIImage *)imageWithContentsOfURL:(nonnull NSURL *)url;
/// A new image of a file, or nil.
+ (nullable CIImage *)imageWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<CIImageOption,id> *)options;
/// A new image of a file's bytes, or nil.
+ (nullable CIImage *)imageWithData:(nonnull NSData *)data;
/// A new image of a file's bytes, or nil.
+ (nullable CIImage *)imageWithData:(nonnull NSData *)data options:(nullable NSDictionary<CIImageOption,id> *)options;
/// A new image of an image buffer.
+ (nonnull CIImage *)imageWithCVImageBuffer:(nonnull CVImageBufferRef)imageBuffer API_AVAILABLE(macos(10.4));
/// A new image of an image buffer.
+ (nonnull CIImage *)imageWithCVImageBuffer:(nonnull CVImageBufferRef)imageBuffer options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.4));
/// A new image of a pixel buffer.
+ (nonnull CIImage *)imageWithCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer API_AVAILABLE(macos(10.11));
/// A new image of a pixel buffer.
+ (nonnull CIImage *)imageWithCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.11));
/// A new image of a surface.
+ (nonnull CIImage *)imageWithIOSurface:(nonnull IOSurfaceRef)surface API_AVAILABLE(macos(10.6));
/// A new image of a surface.
+ (nonnull CIImage *)imageWithIOSurface:(nonnull IOSurfaceRef)surface options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.6));
/// A new image of one color, without bounds.
+ (nonnull CIImage *)imageWithColor:(nonnull CIColor *)color;
/// An image without pixels.
+ (nonnull CIImage *)emptyImage;
/// Opaque black everywhere.
@property (readonly, strong, class) CIImage *blackImage API_AVAILABLE(macos(10.15));
/// Opaque white everywhere.
@property (readonly, strong, class) CIImage *whiteImage API_AVAILABLE(macos(10.15));
/// Opaque gray everywhere.
@property (readonly, strong, class) CIImage *grayImage API_AVAILABLE(macos(10.15));
/// Opaque red everywhere.
@property (readonly, strong, class) CIImage *redImage API_AVAILABLE(macos(10.15));
/// Opaque green everywhere.
@property (readonly, strong, class) CIImage *greenImage API_AVAILABLE(macos(10.15));
/// Opaque blue everywhere.
@property (readonly, strong, class) CIImage *blueImage API_AVAILABLE(macos(10.15));
/// Opaque cyan everywhere.
@property (readonly, strong, class) CIImage *cyanImage API_AVAILABLE(macos(10.15));
/// Opaque magenta everywhere.
@property (readonly, strong, class) CIImage *magentaImage API_AVAILABLE(macos(10.15));
/// Opaque yellow everywhere.
@property (readonly, strong, class) CIImage *yellowImage API_AVAILABLE(macos(10.15));
/// Clear everywhere.
@property (readonly, strong, class) CIImage *clearImage API_AVAILABLE(macos(10.15));
/// Makes an image of a Core Graphics image.
- (nonnull instancetype)initWithCGImage:(nonnull CGImageRef)image;
/// Makes an image of a Core Graphics image, with options.
- (nonnull instancetype)initWithCGImage:(nonnull CGImageRef)image options:(nullable NSDictionary<CIImageOption,id> *)options;
/// Makes an image of one of the images in a source.
- (nonnull instancetype)initWithCGImageSource:(nonnull CGImageSourceRef)source index:(size_t)index options:(nullable NSDictionary<CIImageOption,id> *)dict API_AVAILABLE(macos(10.15));
/// Makes an image of a layer's content.
- (nonnull instancetype)initWithCGLayer:(nonnull CGLayerRef)layer API_DEPRECATED("No longer supported.", macos(10.4, 10.11));
/// Makes an image of a layer's content.
- (nonnull instancetype)initWithCGLayer:(nonnull CGLayerRef)layer options:(nullable NSDictionary<CIImageOption,id> *)options API_DEPRECATED("No longer supported.", macos(10.4, 10.11));
/// Reads the bytes of an image file, or returns nil.
- (nullable instancetype)initWithData:(nonnull NSData *)data;
/// Reads the bytes of an image file, or returns nil.
- (nullable instancetype)initWithData:(nonnull NSData *)data options:(nullable NSDictionary<CIImageOption,id> *)options;
/// Makes an image of pixels in memory, the top row first.
- (nonnull instancetype)initWithBitmapData:(nonnull NSData *)data bytesPerRow:(size_t)bytesPerRow size:(CGSize)size format:(CIFormat)format colorSpace:(nullable CGColorSpaceRef)colorSpace;
/// Makes an image of an OpenGL texture. OpenGL isn't read, so it is empty.
- (nonnull instancetype)initWithTexture:(unsigned int)name size:(CGSize)size flipped:(BOOL)flipped colorSpace:(nullable CGColorSpaceRef)colorSpace API_DEPRECATED("No longer supported.", macos(10.4, 10.14));
/// Makes an image of an OpenGL texture. OpenGL isn't read, so it is empty.
- (nonnull instancetype)initWithTexture:(unsigned int)name size:(CGSize)size flipped:(BOOL)flipped options:(nullable NSDictionary<CIImageOption,id> *)options API_DEPRECATED("No longer supported.", macos(10.9, 10.14));
/// Makes an image of a Metal texture, whose first row is the lowest.
- (nullable instancetype)initWithMTLTexture:(nonnull id<MTLTexture>)texture options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.11));
/// Reads an image file, or returns nil.
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url;
/// Reads an image file, or returns nil.
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url options:(nullable NSDictionary<CIImageOption,id> *)options;
/// Makes an image of a surface.
- (nonnull instancetype)initWithIOSurface:(nonnull IOSurfaceRef)surface API_AVAILABLE(macos(10.6));
/// Makes an image of a surface.
- (nonnull instancetype)initWithIOSurface:(nonnull IOSurfaceRef)surface options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.6));
/// Makes an image of one plane of a surface.
- (nonnull instancetype)initWithIOSurface:(nonnull IOSurfaceRef)surface plane:(size_t)plane format:(CIFormat)format options:(nullable NSDictionary<CIImageOption,id> *)options API_DEPRECATED("No longer supported.", macos(10.9, 10.11));
/// Makes an image of an image buffer.
- (nonnull instancetype)initWithCVImageBuffer:(nonnull CVImageBufferRef)imageBuffer API_AVAILABLE(macos(10.4));
/// Makes an image of an image buffer.
- (nonnull instancetype)initWithCVImageBuffer:(nonnull CVImageBufferRef)imageBuffer options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.4));
/// Makes an image of a pixel buffer.
- (nonnull instancetype)initWithCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer API_AVAILABLE(macos(10.11));
/// Makes an image of a pixel buffer.
- (nonnull instancetype)initWithCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.11));
/// Makes an image of one color, without bounds.
- (nonnull instancetype)initWithColor:(nonnull CIColor *)color;
/// The image after a transform.
- (nonnull CIImage *)imageByApplyingTransform:(CGAffineTransform)matrix;
/// The image after a transform, made smaller with more care if asked.
- (nonnull CIImage *)imageByApplyingTransform:(CGAffineTransform)matrix highQualityDownsample:(BOOL)highQualityDownsample API_AVAILABLE(macos(10.12));
/// The image, turned from an orientation of 1 to 8 to upright.
- (nonnull CIImage *)imageByApplyingOrientation:(int)orientation API_AVAILABLE(macos(10.10));
/// The transform that turns it from an orientation to upright.
- (CGAffineTransform)imageTransformForOrientation:(int)orientation API_AVAILABLE(macos(10.10));
/// The image, turned from an orientation to upright.
- (nonnull CIImage *)imageByApplyingCGOrientation:(CGImagePropertyOrientation)orientation API_AVAILABLE(macos(10.13));
/// The transform that turns it from an orientation to upright.
- (CGAffineTransform)imageTransformForCGOrientation:(CGImagePropertyOrientation)orientation API_AVAILABLE(macos(10.13));
/// The image on top of another.
- (nonnull CIImage *)imageByCompositingOverImage:(nonnull CIImage *)dest API_AVAILABLE(macos(10.4));
/// The part inside a rectangle, which stays where it is.
- (nonnull CIImage *)imageByCroppingToRect:(CGRect)rect;
/// The image, with the pixels at its edges going on for ever.
- (nonnull CIImage *)imageByClampingToExtent API_AVAILABLE(macos(10.10));
/// A part of the image, with the pixels at its edges going on for ever.
- (nonnull CIImage *)imageByClampingToRect:(CGRect)rect API_AVAILABLE(macos(10.12));
/// What a filter makes of the image, with inputs.
- (nonnull CIImage *)imageByApplyingFilter:(nonnull NSString *)filterName withInputParameters:(nullable NSDictionary<NSString *,id> *)params API_AVAILABLE(macos(10.10));
/// What a filter makes of the image.
- (nonnull CIImage *)imageByApplyingFilter:(nonnull NSString *)filterName API_AVAILABLE(macos(10.13));
/// Takes the colors to be in a space, and brings them to the working space.
- (nullable CIImage *)imageByColorMatchingColorSpaceToWorkingSpace:(nonnull CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.12));
/// Brings the colors from the working space to another.
- (nullable CIImage *)imageByColorMatchingWorkingSpaceToColorSpace:(nonnull CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.12));
/// The colors multiplied by their alpha.
- (nonnull CIImage *)imageByPremultiplyingAlpha API_AVAILABLE(macos(10.12));
/// The colors divided by their alpha.
- (nonnull CIImage *)imageByUnpremultiplyingAlpha API_AVAILABLE(macos(10.12));
/// The image, opaque inside a rectangle and clear around it.
- (nonnull CIImage *)imageBySettingAlphaOneInExtent:(CGRect)extent API_AVAILABLE(macos(10.12));
/// The image, blurred.
- (nonnull CIImage *)imageByApplyingGaussianBlurWithSigma:(double)sigma API_AVAILABLE(macos(10.12));
/// The image with other properties.
- (nonnull CIImage *)imageBySettingProperties:(nonnull NSDictionary *)properties API_AVAILABLE(macos(10.12));
/// The image, smooth when it is enlarged.
- (nonnull CIImage *)imageBySamplingLinear API_AVAILABLE(macos(10.13));
/// The image, with sharp pixels when it is enlarged.
- (nonnull CIImage *)imageBySamplingNearest API_AVAILABLE(macos(10.13));
/// The image, whose pixels may be kept once computed.
- (nonnull CIImage *)imageByInsertingIntermediate API_AVAILABLE(macos(10.14));
/// The image, whose pixels may be kept once computed if asked.
- (nonnull CIImage *)imageByInsertingIntermediate:(BOOL)cache API_AVAILABLE(macos(10.14));
/// The image, whose pixels may be kept in tiles.
- (nonnull CIImage *)imageByInsertingTiledIntermediate API_AVAILABLE(macos(26.0));
/// The image. Gain maps aren't applied.
- (nonnull CIImage *)imageByApplyingGainMap:(nonnull CIImage *)gainmap API_AVAILABLE(macos(15.0));
/// The image. Gain maps aren't applied.
- (nonnull CIImage *)imageByApplyingGainMap:(nonnull CIImage *)gainmap headroom:(float)headroom API_AVAILABLE(macos(15.0));
/// The image with another headroom.
- (nonnull CIImage *)imageBySettingContentHeadroom:(float)headroom API_AVAILABLE(macos(26.0));
/// The image with another average brightness.
- (nonnull CIImage *)imageBySettingContentAverageLightLevel:(float)average API_AVAILABLE(macos(26.0));
/// The area that has pixels.
@property (readonly, atomic) CGRect extent;
/// Whether it is known to have no clear pixels.
@property (readonly, getter=isOpaque, nonatomic) BOOL opaque;
/// The properties it was made with, or read from its file.
@property (readonly, atomic) NSDictionary<NSString *,id> *properties API_AVAILABLE(macos(10.8));
/// The shape that has pixels.
@property (readonly, atomic) CIFilterShape *definition API_AVAILABLE(macos(10.4));
/// The file it was read from, or nil.
@property (readonly, atomic, nullable) NSURL *url API_AVAILABLE(macos(10.4));
/// The space of the pixels it was made with, or nil.
@property (readonly, atomic, nullable) CGColorSpaceRef colorSpace API_AVAILABLE(macos(10.4));
/// How much brighter than white it gets, or 0 if that isn't known.
@property (readonly, nonatomic) float contentHeadroom API_AVAILABLE(macos(15.0));
/// How bright it is on average, or 0 if that isn't known.
@property (readonly, nonatomic) float contentAverageLightLevel API_AVAILABLE(macos(26.0));
/// The pixel buffer it was made with, or nil.
@property (readonly, nonatomic, nullable) CVPixelBufferRef pixelBuffer API_AVAILABLE(macos(10.12));
/// The Core Graphics image it was made with, or nil.
@property (readonly, nonatomic, nullable) CGImageRef CGImage API_AVAILABLE(macos(10.12));
/// The texture it was made with, or nil.
@property (readonly, nonatomic, nullable) id<MTLTexture> metalTexture API_AVAILABLE(macos(15.0));
/// The part of another image that a part of this one is made from.
- (CGRect)regionOfInterestForImage:(nonnull CIImage *)image inRect:(CGRect)rect API_AVAILABLE(macos(10.11));
@end

/// The key of an option for finding improvements.
typedef NSString *CIImageAutoAdjustmentOption __attribute__((swift_wrapper(enum)));
/// Whether to improve the colors.
__attribute__((visibility("default"))) extern const CIImageAutoAdjustmentOption kCIImageAutoAdjustEnhance API_AVAILABLE(macos(10.8));
/// Whether to remove red eyes.
__attribute__((visibility("default"))) extern const CIImageAutoAdjustmentOption kCIImageAutoAdjustRedEye API_AVAILABLE(macos(10.8));
/// The faces that were found.
__attribute__((visibility("default"))) extern const CIImageAutoAdjustmentOption kCIImageAutoAdjustFeatures API_AVAILABLE(macos(10.8));
/// Whether to cut the image.
__attribute__((visibility("default"))) extern const CIImageAutoAdjustmentOption kCIImageAutoAdjustCrop API_AVAILABLE(macos(10.10));
/// Whether to make the horizon level.
__attribute__((visibility("default"))) extern const CIImageAutoAdjustmentOption kCIImageAutoAdjustLevel API_AVAILABLE(macos(10.10));

/// Finds what would improve an image. Nothing is suggested here.
@interface CIImage(AutoAdjustment)
/// Filters that would improve it, which are none.
- (nonnull NSArray<CIFilter *> *)autoAdjustmentFilters API_AVAILABLE(macos(10.8));
/// Filters that would improve it, which are none.
- (nonnull NSArray<CIFilter *> *)autoAdjustmentFiltersWithOptions:(nullable NSDictionary<CIImageAutoAdjustmentOption,id> *)options API_AVAILABLE(macos(10.8));
@end

/// Colors as L*a*b*.
@interface CIImage(LabConversion)
/// The image with L*, a* and b* in place of red, green and blue.
- (nonnull CIImage *)imageByConvertingWorkingSpaceToLab API_AVAILABLE(macos(13.0));
/// The reverse of that.
- (nonnull CIImage *)imageByConvertingLabToWorkingSpace API_AVAILABLE(macos(13.0));
@end

/// Images of depth data. It isn't read.
@interface CIImage(AVDepthData)
/// The depth data it was made with, or nil.
@property (readonly, nonatomic, nullable) AVDepthData *depthData API_AVAILABLE(macos(10.13));
/// Returns nil.
- (nullable instancetype)initWithDepthData:(nonnull AVDepthData *)data options:(nullable NSDictionary<NSString *,id> *)options API_AVAILABLE(macos(10.13));
/// Returns nil.
- (nullable instancetype)initWithDepthData:(nonnull AVDepthData *)data API_AVAILABLE(macos(10.13));
/// Returns nil.
+ (nullable instancetype)imageWithDepthData:(nonnull AVDepthData *)data options:(nullable NSDictionary<NSString *,id> *)options API_AVAILABLE(macos(10.13));
/// Returns nil.
+ (nullable instancetype)imageWithDepthData:(nonnull AVDepthData *)data API_AVAILABLE(macos(10.13));
@end

/// Images of a person's matte. It isn't read.
@interface CIImage(AVPortraitEffectsMatte)
/// The matte it was made with, or nil.
@property (readonly, nonatomic, nullable) AVPortraitEffectsMatte *portraitEffectsMatte API_AVAILABLE(macos(10.14));
/// Returns nil.
- (nullable instancetype)initWithPortaitEffectsMatte:(nonnull AVPortraitEffectsMatte *)matte options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.14));
/// Returns nil.
- (nullable instancetype)initWithPortaitEffectsMatte:(nonnull AVPortraitEffectsMatte *)matte API_AVAILABLE(macos(10.13));
/// Returns nil.
+ (nullable instancetype)imageWithPortaitEffectsMatte:(nonnull AVPortraitEffectsMatte *)matte options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.14));
/// Returns nil.
+ (nullable instancetype)imageWithPortaitEffectsMatte:(nonnull AVPortraitEffectsMatte *)matte API_AVAILABLE(macos(10.14));
@end

/// Images of the matte of a part of a person. It isn't read.
@interface CIImage(AVSemanticSegmentationMatte)
/// The matte it was made with, or nil.
@property (readonly, nonatomic, nullable) AVSemanticSegmentationMatte *semanticSegmentationMatte API_AVAILABLE(macos(10.15));
/// Returns nil.
- (nullable instancetype)initWithSemanticSegmentationMatte:(nonnull AVSemanticSegmentationMatte *)matte options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.15));
/// Returns nil.
- (nullable instancetype)initWithSemanticSegmentationMatte:(nonnull AVSemanticSegmentationMatte *)matte API_AVAILABLE(macos(10.15));
/// Returns nil.
+ (nullable instancetype)imageWithSemanticSegmentationMatte:(nonnull AVSemanticSegmentationMatte *)matte options:(nullable NSDictionary<CIImageOption,id> *)options API_AVAILABLE(macos(10.15));
/// Returns nil.
+ (nullable instancetype)imageWithSemanticSegmentationMatte:(nonnull AVSemanticSegmentationMatte *)matte API_AVAILABLE(macos(10.15));
@end

#endif

#ifdef __cplusplus
}
#endif
