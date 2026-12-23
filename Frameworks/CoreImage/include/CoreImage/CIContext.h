#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CIImage.h>
#include <CoreImage/CoreImageDefines.h>
#include <CoreVideo/CoreVideo.h>

#define COREIMAGE_SUPPORTS_OPENGLES 0

#include <OpenGL/CGLTypes.h>

@class CIFilter;
@protocol MTLDevice;
@protocol MTLTexture;
@protocol MTLCommandBuffer;
@protocol MTLCommandQueue;
@protocol MTLBuffer;
@class CIContext;
/// The key of an option of a context.
typedef NSString *CIContextOption __attribute__((swift_wrapper(enum)));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
/// The color space of results that name none.
__attribute__((visibility("default"))) extern const CIContextOption _Nonnull kCIContextOutputColorSpace;
/// The color space it computes in, or NSNull for none.
__attribute__((visibility("default"))) extern const CIContextOption _Nonnull kCIContextWorkingColorSpace;
/// The pixel format it computes in, as a number.
__attribute__((visibility("default"))) extern const CIContextOption kCIContextWorkingFormat API_AVAILABLE(macos(10.4));
/// Whether images are made smaller with more care.
__attribute__((visibility("default"))) extern const CIContextOption kCIContextHighQualityDownsample API_AVAILABLE(macos(10.11));
/// Whether results are multiplied by their alpha.
__attribute__((visibility("default"))) extern const CIContextOption kCIContextOutputPremultiplied API_AVAILABLE(macos(10.4));
/// Whether it keeps what it computed on the way.
__attribute__((visibility("default"))) extern const CIContextOption kCIContextCacheIntermediates API_AVAILABLE(macos(10.12));
/// Whether the CPU does the work.
__attribute__((visibility("default"))) extern const CIContextOption _Nonnull kCIContextUseSoftwareRenderer;
/// Whether other work goes first.
__attribute__((visibility("default"))) extern const CIContextOption kCIContextPriorityRequestLow API_AVAILABLE(macos(10.12));
/// Whether a GPU that uses less power will do.
__attribute__((visibility("default"))) extern const CIContextOption kCIContextAllowLowPower API_AVAILABLE(macos(10.12));
/// A name to tell the context by.
__attribute__((visibility("default"))) extern const CIContextOption kCIContextName API_AVAILABLE(macos(10.14));
/// The most memory to use, in megabytes.
__attribute__((visibility("default"))) extern const CIContextOption kCIContextMemoryLimit API_AVAILABLE(macos(14.0));
/// The cache for textures of pixel buffers.
__attribute__((visibility("default"))) extern const CIContextOption kCIContextCVMetalTextureCache API_AVAILABLE(macos(26.0));

/// Computes the pixels of images.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface CIContext : NSObject {
@protected
    void *_priv;
}
/// A new context for OpenGL. Nothing is drawn with OpenGL.
+ (nonnull CIContext *)contextWithCGLContext:(nonnull CGLContextObj)cglctx pixelFormat:(nullable CGLPixelFormatObj)pixelFormat colorSpace:(nullable CGColorSpaceRef)colorSpace options:(nullable NSDictionary<CIContextOption,id> *)options API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
/// A new context for OpenGL. Nothing is drawn with OpenGL.
+ (nonnull CIContext *)contextWithCGLContext:(nonnull CGLContextObj)cglctx pixelFormat:(nullable CGLPixelFormatObj)pixelFormat options:(nullable NSDictionary<CIContextOption,id> *)options API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
/// A new context that draws into a Core Graphics context.
+ (nonnull CIContext *)contextWithCGContext:(nonnull CGContextRef)cgctx options:(nullable NSDictionary<CIContextOption,id> *)options API_AVAILABLE(macos(10.4));
/// A new context with options.
+ (nonnull CIContext *)contextWithOptions:(nullable NSDictionary<CIContextOption,id> *)options API_AVAILABLE(macos(10.4));
/// A new context.
+ (nonnull CIContext *)context API_AVAILABLE(macos(10.4));
/// Makes a context with options.
- (nonnull instancetype)initWithOptions:(nullable NSDictionary<CIContextOption,id> *)options API_AVAILABLE(macos(10.4));
/// Makes a context without options.
- (nonnull instancetype)init API_AVAILABLE(macos(10.4));
/// A new context for a Metal device. The CPU does the work.
+ (nonnull CIContext *)contextWithMTLDevice:(nonnull id<MTLDevice>)device API_AVAILABLE(macos(10.11));
/// A new context for a Metal device, with options. The CPU does the work.
+ (nonnull CIContext *)contextWithMTLDevice:(nonnull id<MTLDevice>)device options:(nullable NSDictionary<CIContextOption,id> *)options API_AVAILABLE(macos(10.11));
/// A new context for a Metal queue. The CPU does the work.
+ (nonnull CIContext *)contextWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue API_AVAILABLE(macos(10.15));
/// A new context for a Metal queue, with options. The CPU does the work.
+ (nonnull CIContext *)contextWithMTLCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue options:(nullable NSDictionary<CIContextOption,id> *)options API_AVAILABLE(macos(10.15));
/// The color space it computes in, or nil if colors aren't matched.
@property (readonly, nonatomic, nullable) CGColorSpaceRef workingColorSpace API_AVAILABLE(macos(10.11));
/// The pixel format it computes in.
@property (readonly, nonatomic) CIFormat workingFormat API_AVAILABLE(macos(10.11));
/// Draws a part of an image with its lower left corner at a point.
- (void)drawImage:(nonnull CIImage *)image atPoint:(CGPoint)atPoint fromRect:(CGRect)fromRect API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
/// Draws a part of an image, scaled to fill a rectangle.
- (void)drawImage:(nonnull CIImage *)image inRect:(CGRect)inRect fromRect:(CGRect)fromRect;
/// Makes a layer that goes with the context it draws into. The caller releases it.
- (nullable CGLayerRef)createCGLayerWithSize:(CGSize)size info:(nullable CFDictionaryRef)info __attribute__((cf_returns_retained)) API_DEPRECATED("No longer supported.", macos(10.4, 10.11));
/// Writes a part of an image to memory, the top row first.
- (void)render:(nonnull CIImage *)image toBitmap:(nonnull void *)data rowBytes:(ptrdiff_t)rowBytes bounds:(CGRect)bounds format:(CIFormat)format colorSpace:(nullable CGColorSpaceRef)colorSpace;
/// Writes a part of an image to a surface, where it lies in the image.
- (void)render:(nonnull CIImage *)image toIOSurface:(nonnull IOSurfaceRef)surface bounds:(CGRect)bounds colorSpace:(nullable CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.6));
/// Writes an image to a pixel buffer.
- (void)render:(nonnull CIImage *)image toCVPixelBuffer:(nonnull CVPixelBufferRef)buffer API_AVAILABLE(macos(10.11));
/// Writes a part of an image to a pixel buffer, where it lies in the image.
- (void)render:(nonnull CIImage *)image toCVPixelBuffer:(nonnull CVPixelBufferRef)buffer bounds:(CGRect)bounds colorSpace:(nullable CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.11));
/// Writes a part of an image to a texture, whose first row is the image's lowest.
- (void)render:(nonnull CIImage *)image toMTLTexture:(nonnull id<MTLTexture>)texture commandBuffer:(nullable id<MTLCommandBuffer>)commandBuffer bounds:(CGRect)bounds colorSpace:(nonnull CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.11));
/// Gives back what isn't in use.
- (void)reclaimResources API_AVAILABLE(macos(10.4));
/// Forgets what it computed before.
- (void)clearCaches API_AVAILABLE(macos(10.4));
/// The largest image it takes.
- (CGSize)inputImageMaximumSize API_UNAVAILABLE(macos);
/// The largest image it makes.
- (CGSize)outputImageMaximumSize API_UNAVAILABLE(macos);
@end

/// Core Graphics images of images.
@interface CIContext(createCGImage)
/// Makes an image of a part, with 8 bits for each component. The caller releases it.
- (nullable CGImageRef)createCGImage:(nonnull CIImage *)image fromRect:(CGRect)fromRect __attribute__((cf_returns_retained));
/// Makes an image of a part in a format and a color space. The caller releases it.
- (nullable CGImageRef)createCGImage:(nonnull CIImage *)image fromRect:(CGRect)fromRect format:(CIFormat)format colorSpace:(nullable CGColorSpaceRef)colorSpace __attribute__((cf_returns_retained));
/// The same; the pixels may be computed when they are needed.
- (nullable CGImageRef)createCGImage:(nonnull CIImage *)image fromRect:(CGRect)fromRect format:(CIFormat)format colorSpace:(nullable CGColorSpaceRef)colorSpace deferred:(BOOL)deferred __attribute__((cf_returns_retained)) API_AVAILABLE(macos(10.12));
/// The same. The brightness isn't measured.
- (nullable CGImageRef)createCGImage:(nonnull CIImage *)image fromRect:(CGRect)fromRect format:(CIFormat)format colorSpace:(nullable CGColorSpaceRef)colorSpace deferred:(BOOL)deferred calculateHDRStats:(BOOL)calculateHDRStats __attribute__((cf_returns_retained)) API_AVAILABLE(macos(26.0));
@end

/// Measures how bright images are. Nothing is measured yet.
@interface CIContext(CalculateHDRStats)
/// Leaves the surface as it is.
- (void)calculateHDRStatsForIOSurface:(nonnull IOSurfaceRef)surface API_AVAILABLE(macos(26.0));
/// Leaves the pixel buffer as it is.
- (void)calculateHDRStatsForCVPixelBuffer:(nonnull CVPixelBufferRef)buffer API_AVAILABLE(macos(26.0));
/// Returns the image as it is.
- (nonnull CGImageRef)calculateHDRStatsForCGImage:(nonnull CGImageRef)cgimage __attribute__((cf_returns_retained)) API_AVAILABLE(macos(26.0));
/// Returns the image as it is.
- (nullable CIImage *)calculateHDRStatsForImage:(nonnull CIImage *)image API_AVAILABLE(macos(26.0));
@end

/// GPUs that no display is connected to. None is used.
@interface CIContext(OfflineGPUSupport)
/// The number of such GPUs.
+ (unsigned int)offlineGPUCount API_AVAILABLE(macos(10.10));
/// A context for one of them, or nil.
+ (nullable CIContext *)contextForOfflineGPUAtIndex:(unsigned int)index API_DEPRECATED("No longer supported.", macos(10.10, 10.14));
/// A context for one of them, or nil.
+ (nullable CIContext *)contextForOfflineGPUAtIndex:(unsigned int)index colorSpace:(nullable CGColorSpaceRef)colorSpace options:(nullable NSDictionary<CIContextOption,id> *)options sharedContext:(nullable CGLContextObj)sharedContext API_DEPRECATED("No longer supported.", macos(10.10, 10.14));
@end

/// The key of an option for writing a file.
typedef NSString *CIImageRepresentationOption __attribute__((swift_wrapper(enum)));
/// Depth data to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationAVDepthData API_AVAILABLE(macos(10.13));
/// An image of the depth to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationDepthImage API_AVAILABLE(macos(10.13));
/// An image of the disparity to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationDisparityImage API_AVAILABLE(macos(10.13));
/// A matte of the person to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationAVPortraitEffectsMatte API_AVAILABLE(macos(10.14));
/// An image of the person's matte to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationPortraitEffectsMatteImage API_AVAILABLE(macos(10.14));
/// Mattes of parts of a person to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationAVSemanticSegmentationMattes API_AVAILABLE(macos(10.15));
/// An image of the skin matte to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationSemanticSegmentationSkinMatteImage API_AVAILABLE(macos(10.15));
/// An image of the hair matte to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationSemanticSegmentationHairMatteImage API_AVAILABLE(macos(10.15));
/// An image of the teeth matte to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationSemanticSegmentationTeethMatteImage API_AVAILABLE(macos(10.15));
/// An image of the glasses matte to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationSemanticSegmentationGlassesMatteImage API_AVAILABLE(macos(11.0));
/// An image of the sky matte to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationSemanticSegmentationSkyMatteImage API_AVAILABLE(macos(11.1));
/// The same image with its full brightness.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationHDRImage API_AVAILABLE(macos(15.0));
/// The gain map to add.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationHDRGainMapImage API_AVAILABLE(macos(11.0));
/// Whether the gain map has three components.
__attribute__((visibility("default"))) extern const CIImageRepresentationOption kCIImageRepresentationHDRGainMapAsRGB API_AVAILABLE(macos(15.0));

/// Image files of images.
@interface CIContext(ImageRepresentation)
/// The bytes of a TIFF file, or nil.
- (nullable NSData *)TIFFRepresentationOfImage:(nonnull CIImage *)image format:(CIFormat)format colorSpace:(nonnull CGColorSpaceRef)colorSpace options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options API_AVAILABLE(macos(10.12));
/// The bytes of a JPEG file, or nil.
- (nullable NSData *)JPEGRepresentationOfImage:(nonnull CIImage *)image colorSpace:(nonnull CGColorSpaceRef)colorSpace options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options API_AVAILABLE(macos(10.12));
/// The bytes of a HEIF file, or nil.
- (nullable NSData *)HEIFRepresentationOfImage:(nonnull CIImage *)image format:(CIFormat)format colorSpace:(nonnull CGColorSpaceRef)colorSpace options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options API_AVAILABLE(macos(10.13.4));
/// The bytes of a HEIF file with 10 bits, or nil.
- (nullable NSData *)HEIF10RepresentationOfImage:(nonnull CIImage *)image colorSpace:(nonnull CGColorSpaceRef)colorSpace options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options error:(NSError * _Nullable * _Nullable)errorPtr API_AVAILABLE(macos(12.0));
/// The bytes of a PNG file, or nil.
- (nullable NSData *)PNGRepresentationOfImage:(nonnull CIImage *)image format:(CIFormat)format colorSpace:(nonnull CGColorSpaceRef)colorSpace options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options API_AVAILABLE(macos(10.13));
/// The bytes of an OpenEXR file, or nil.
- (nullable NSData *)OpenEXRRepresentationOfImage:(nonnull CIImage *)image options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options error:(NSError * _Nullable * _Nullable)errorPtr API_AVAILABLE(macos(14.0));
/// Writes a TIFF file.
- (BOOL)writeTIFFRepresentationOfImage:(nonnull CIImage *)image toURL:(nonnull NSURL *)url format:(CIFormat)format colorSpace:(nonnull CGColorSpaceRef)colorSpace options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options error:(NSError * _Nullable * _Nullable)errorPtr API_AVAILABLE(macos(10.12));
/// Writes a PNG file.
- (BOOL)writePNGRepresentationOfImage:(nonnull CIImage *)image toURL:(nonnull NSURL *)url format:(CIFormat)format colorSpace:(nonnull CGColorSpaceRef)colorSpace options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options error:(NSError * _Nullable * _Nullable)errorPtr API_AVAILABLE(macos(10.13));
/// Writes a JPEG file.
- (BOOL)writeJPEGRepresentationOfImage:(nonnull CIImage *)image toURL:(nonnull NSURL *)url colorSpace:(nonnull CGColorSpaceRef)colorSpace options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options error:(NSError * _Nullable * _Nullable)errorPtr API_AVAILABLE(macos(10.12));
/// Writes a HEIF file.
- (BOOL)writeHEIFRepresentationOfImage:(nonnull CIImage *)image toURL:(nonnull NSURL *)url format:(CIFormat)format colorSpace:(nonnull CGColorSpaceRef)colorSpace options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options error:(NSError * _Nullable * _Nullable)errorPtr API_AVAILABLE(macos(10.13.4));
/// Writes a HEIF10 file.
- (BOOL)writeHEIF10RepresentationOfImage:(nonnull CIImage *)image toURL:(nonnull NSURL *)url colorSpace:(nonnull CGColorSpaceRef)colorSpace options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options error:(NSError * _Nullable * _Nullable)errorPtr API_AVAILABLE(macos(12.0));
/// Writes a OpenEXR file.
- (BOOL)writeOpenEXRRepresentationOfImage:(nonnull CIImage *)image toURL:(nonnull NSURL *)url options:(nonnull NSDictionary<CIImageRepresentationOption,id> *)options error:(NSError * _Nullable * _Nullable)errorPtr API_AVAILABLE(macos(14.0));
@end

/// Filters that blur by depth. There are none here.
@interface CIContext(CIDepthBlurEffect)
/// Returns nil: depth isn't read.
- (nullable CIFilter *)depthBlurEffectFilterForImageURL:(nonnull NSURL *)url options:(nullable NSDictionary *)options API_AVAILABLE(macos(10.14));
/// Returns nil: depth isn't read.
- (nullable CIFilter *)depthBlurEffectFilterForImageData:(nonnull NSData *)data options:(nullable NSDictionary *)options API_AVAILABLE(macos(10.14));
/// Returns nil: depth isn't read.
- (nullable CIFilter *)depthBlurEffectFilterForImage:(nonnull CIImage *)image disparityImage:(nonnull CIImage *)disparityImage portraitEffectsMatte:(nullable CIImage *)portraitEffectsMatte orientation:(CGImagePropertyOrientation)orientation options:(nullable NSDictionary *)options API_AVAILABLE(macos(10.14));
/// Returns nil: depth isn't read.
- (nullable CIFilter *)depthBlurEffectFilterForImage:(nonnull CIImage *)image disparityImage:(nonnull CIImage *)disparityImage portraitEffectsMatte:(nullable CIImage *)portraitEffectsMatte hairSemanticSegmentation:(nullable CIImage *)hairSemanticSegmentation orientation:(CGImagePropertyOrientation)orientation options:(nullable NSDictionary *)options API_AVAILABLE(macos(10.15));
/// Returns nil: depth isn't read.
- (nullable CIFilter *)depthBlurEffectFilterForImage:(nonnull CIImage *)image disparityImage:(nonnull CIImage *)disparityImage portraitEffectsMatte:(nullable CIImage *)portraitEffectsMatte hairSemanticSegmentation:(nullable CIImage *)hairSemanticSegmentation glassesMatte:(nullable CIImage *)glassesMatte gainMap:(nullable CIImage *)gainMap orientation:(CGImagePropertyOrientation)orientation options:(nullable NSDictionary *)options API_AVAILABLE(macos(11.0));
@end

#endif

#ifdef __cplusplus
}
#endif
