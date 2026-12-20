#import <CoreImage/CIImage.h>
#import <CoreImage/CoreImageDefines.h>
#import <CoreVideo/CoreVideo.h>
#import <Metal/Metal.h>
#if TARGET_OS_OSX
#import <OpenGL/CGLTypes.h>
#endif

NS_ASSUME_NONNULL_BEGIN

@class CIFilter;

/// The name of an option for making a context.
typedef NSString * CIContextOption NS_TYPED_ENUM;

/// Context option: allow the low-power graphics processor.
extern CIContextOption const kCIContextAllowLowPower;
/// Context option: a Core Video texture cache to use.
extern CIContextOption const kCIContextCVMetalTextureCache;
/// Context option: whether intermediate results are kept between renders.
extern CIContextOption const kCIContextCacheIntermediates;
/// Context option: use the high quality method when shrinking.
extern CIContextOption const kCIContextHighQualityDownsample;
/// Context option: the most memory, in megabytes, the context may use.
extern CIContextOption const kCIContextMemoryLimit;
/// Context option: a name for the context, for diagnostics.
extern CIContextOption const kCIContextName;
/// Context option: the color space of rendered output.
extern CIContextOption const kCIContextOutputColorSpace;
/// Context option: whether output is premultiplied by alpha.
extern CIContextOption const kCIContextOutputPremultiplied;
/// Context option: ask for low priority use of the processor.
extern CIContextOption const kCIContextPriorityRequestLow;
/// Context option: render on the CPU.
extern CIContextOption const kCIContextUseSoftwareRenderer;
/// Context option: the color space filters work in.
extern CIContextOption const kCIContextWorkingColorSpace;
/// Context option: the pixel format filters work in.
extern CIContextOption const kCIContextWorkingFormat;

/// The name of an option for the representations of an image.
typedef NSString * CIImageRepresentationOption NS_TYPED_ENUM;

/// Representation option: the av depth data.
extern CIImageRepresentationOption const kCIImageRepresentationAVDepthData;
/// Representation option: the av portrait effects matte.
extern CIImageRepresentationOption const kCIImageRepresentationAVPortraitEffectsMatte;
/// Representation option: the av semantic segmentation mattes.
extern CIImageRepresentationOption const kCIImageRepresentationAVSemanticSegmentationMattes;
/// Representation option: the depth image.
extern CIImageRepresentationOption const kCIImageRepresentationDepthImage;
/// Representation option: the disparity image.
extern CIImageRepresentationOption const kCIImageRepresentationDisparityImage;
/// Representation option: the hdr gain map as rgb.
extern CIImageRepresentationOption const kCIImageRepresentationHDRGainMapAsRGB;
/// Representation option: the hdr gain map image.
extern CIImageRepresentationOption const kCIImageRepresentationHDRGainMapImage;
/// Representation option: the hdr image.
extern CIImageRepresentationOption const kCIImageRepresentationHDRImage;
/// Representation option: the portrait effects matte image.
extern CIImageRepresentationOption const kCIImageRepresentationPortraitEffectsMatteImage;
/// Representation option: the semantic segmentation glasses matte image.
extern CIImageRepresentationOption const kCIImageRepresentationSemanticSegmentationGlassesMatteImage;
/// Representation option: the semantic segmentation hair matte image.
extern CIImageRepresentationOption const kCIImageRepresentationSemanticSegmentationHairMatteImage;
/// Representation option: the semantic segmentation skin matte image.
extern CIImageRepresentationOption const kCIImageRepresentationSemanticSegmentationSkinMatteImage;
/// Representation option: the semantic segmentation sky matte image.
extern CIImageRepresentationOption const kCIImageRepresentationSemanticSegmentationSkyMatteImage;
/// Representation option: the semantic segmentation teeth matte image.
extern CIImageRepresentationOption const kCIImageRepresentationSemanticSegmentationTeethMatteImage;

/// What renders images: it draws them into a bitmap, a Core Graphics context or an image file's data. Rendering is
/// done on the processor, whatever device the context is made for. A context may be used from several threads.
NS_SWIFT_SENDABLE
@interface CIContext : NSObject

#if TARGET_OS_OSX
/// Makes a context for an OpenGL context; it renders on the processor all the same.
+ (CIContext *)contextWithCGLContext:(CGLContextObj)cglctx pixelFormat:(nullable CGLPixelFormatObj)pixelFormat
                          colorSpace:(nullable CGColorSpaceRef)colorSpace options:(nullable NSDictionary<CIContextOption, id> *)options
    NS_DEPRECATED_MAC(10_6, 10_14);
/// Makes a context for an OpenGL context; it renders on the processor all the same.
+ (CIContext *)contextWithCGLContext:(CGLContextObj)cglctx pixelFormat:(nullable CGLPixelFormatObj)pixelFormat
                             options:(nullable NSDictionary<CIContextOption, id> *)options NS_DEPRECATED_MAC(10_4, 10_6);
#endif
/// Makes a context that draws into a Core Graphics context.
+ (CIContext *)contextWithCGContext:(CGContextRef)cgctx options:(nullable NSDictionary<CIContextOption, id> *)options;
/// Makes a context with options.
+ (CIContext *)contextWithOptions:(nullable NSDictionary<CIContextOption, id> *)options;
/// Makes a context with the default options.
+ (CIContext *)context;
/// Makes a context with options.
- (instancetype)initWithOptions:(nullable NSDictionary<CIContextOption, id> *)options;
/// Makes a context with the default options.
- (instancetype)init;
/// Makes a context for a Metal device; it renders on the processor all the same.
+ (CIContext *)contextWithMTLDevice:(id<MTLDevice>)device;
/// Makes a context for a Metal device, with options; it renders on the processor all the same.
+ (CIContext *)contextWithMTLDevice:(id<MTLDevice>)device options:(nullable NSDictionary<CIContextOption, id> *)options;
/// Makes a context for a Metal command queue; it renders on the processor all the same.
+ (CIContext *)contextWithMTLCommandQueue:(id<MTLCommandQueue>)commandQueue;
/// Makes a context for a Metal command queue, with options; it renders on the processor all the same.
+ (CIContext *)contextWithMTLCommandQueue:(id<MTLCommandQueue>)commandQueue options:(nullable NSDictionary<CIContextOption, id> *)options;

/// The color space filters work in.
@property (nullable, nonatomic, readonly) CGColorSpaceRef workingColorSpace;
/// The pixel format filters work in.
@property (nonatomic, readonly) CIFormat workingFormat;

/// Draws a part of an image at a point of the context's Core Graphics context.
- (void)drawImage:(CIImage *)image atPoint:(CGPoint)atPoint fromRect:(CGRect)fromRect NS_DEPRECATED(10_4, 10_8, 5_0, 6_0);
/// Draws a part of an image, stretched to fill a rectangle of the context's Core Graphics context. An empty or infinite
/// source rectangle means the whole image. A context made without a Core Graphics context draws nothing.
- (void)drawImage:(CIImage *)image inRect:(CGRect)inRect fromRect:(CGRect)fromRect;
/// Makes a layer from the context; layers are not made, so nil.
- (nullable CGLayerRef)createCGLayerWithSize:(CGSize)size info:(nullable CFDictionaryRef)info CF_RETURNS_RETAINED NS_DEPRECATED_MAC(10_4, 10_11);
/// Renders a rectangle of an image into memory, rows `rowBytes` apart with the top row first. Nothing is written when the
/// format is not one that is read and written or the memory cannot hold the rectangle.
- (void)render:(CIImage *)image toBitmap:(void *)data rowBytes:(ptrdiff_t)rowBytes bounds:(CGRect)bounds format:(CIFormat)format
    colorSpace:(nullable CGColorSpaceRef)colorSpace;
/// Renders an image into a pixel buffer, over the buffer's own size.
- (void)render:(CIImage *)image toCVPixelBuffer:(CVPixelBufferRef)buffer;
/// Renders a rectangle of an image into a pixel buffer; only 32-bit BGRA, ARGB and RGBA buffers are written.
- (void)render:(CIImage *)image toCVPixelBuffer:(CVPixelBufferRef)buffer bounds:(CGRect)bounds colorSpace:(nullable CGColorSpaceRef)colorSpace;
/// Renders an image into a Metal texture; textures are not written, so nothing happens.
- (void)render:(CIImage *)image toMTLTexture:(id<MTLTexture>)texture commandBuffer:(nullable id<MTLCommandBuffer>)commandBuffer
        bounds:(CGRect)bounds colorSpace:(CGColorSpaceRef)colorSpace;

/// Lets go of what the context keeps between renders.
- (void)reclaimResources;
/// Lets go of what the context caches.
- (void)clearCaches;
/// The largest image the context takes as input.
- (CGSize)inputImageMaximumSize;
/// The largest image the context makes as output.
- (CGSize)outputImageMaximumSize;

@end

@interface CIContext (createCGImage)

/// Renders a rectangle of an image to a new `CGImage` (8 bits a component, sRGB, premultiplied). Nil for an empty or infinite
/// rectangle, one that does not touch the image's extent, or one with more than 8192 by 8192 pixels.
- (nullable CGImageRef)createCGImage:(CIImage *)image fromRect:(CGRect)fromRect CF_RETURNS_RETAINED;
/// Renders a rectangle of an image to a new `CGImage`, in a format and color space; those are not honored, so the image is
/// 8 bits a component, in sRGB.
- (nullable CGImageRef)createCGImage:(CIImage *)image fromRect:(CGRect)fromRect format:(CIFormat)format
                          colorSpace:(nullable CGColorSpaceRef)colorSpace CF_RETURNS_RETAINED;
/// Renders a rectangle of an image to a new `CGImage`, perhaps deferred; the rendering is always done at once.
- (nullable CGImageRef)createCGImage:(CIImage *)image fromRect:(CGRect)fromRect format:(CIFormat)format
                          colorSpace:(nullable CGColorSpaceRef)colorSpace deferred:(BOOL)deferred CF_RETURNS_RETAINED;
/// Renders a rectangle of an image to a new `CGImage`, perhaps deferred and with HDR statistics; the statistics are not made.
- (nullable CGImageRef)createCGImage:(CIImage *)image fromRect:(CGRect)fromRect format:(CIFormat)format
                          colorSpace:(nullable CGColorSpaceRef)colorSpace deferred:(BOOL)deferred calculateHDRStats:(BOOL)calculateHDRStats
    CF_RETURNS_RETAINED;

@end

@interface CIContext (OfflineGPUSupport)

/// How many graphics processors that are not driving a display there are: none.
+ (unsigned int)offlineGPUCount;

@end

@interface CIContext (ImageRepresentation)

/// The image as TIFF data; nil when it cannot be encoded.
- (nullable NSData *)TIFFRepresentationOfImage:(CIImage *)image format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace
                                       options:(NSDictionary<CIImageRepresentationOption, id> *)options;
/// The image as JPEG data; the option `kCGImageDestinationLossyCompressionQuality` sets the quality.
- (nullable NSData *)JPEGRepresentationOfImage:(CIImage *)image colorSpace:(CGColorSpaceRef)colorSpace
                                       options:(NSDictionary<CIImageRepresentationOption, id> *)options;
/// The image as HEIF data; nil when the system cannot encode it.
- (nullable NSData *)HEIFRepresentationOfImage:(CIImage *)image format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace
                                       options:(NSDictionary<CIImageRepresentationOption, id> *)options;
/// The image as 10-bit HEIF data; not made here, so nil and an error.
- (nullable NSData *)HEIF10RepresentationOfImage:(CIImage *)image colorSpace:(CGColorSpaceRef)colorSpace
                                         options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr;
/// The image as PNG data; nil when it cannot be encoded.
- (nullable NSData *)PNGRepresentationOfImage:(CIImage *)image format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace
                                      options:(NSDictionary<CIImageRepresentationOption, id> *)options;
/// The image as OpenEXR data; not made here, so nil and an error.
- (nullable NSData *)OpenEXRRepresentationOfImage:(CIImage *)image options:(NSDictionary<CIImageRepresentationOption, id> *)options
                                            error:(NSError **)errorPtr;
/// Writes the image as TIFF to a file; NO with an error when it cannot be encoded or written.
- (BOOL)writeTIFFRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace
                               options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr;
/// Writes the image as PNG to a file; NO with an error when it cannot be encoded or written.
- (BOOL)writePNGRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace
                              options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr;
/// Writes the image as JPEG to a file; NO with an error when it cannot be encoded or written.
- (BOOL)writeJPEGRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url colorSpace:(CGColorSpaceRef)colorSpace
                               options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr;
/// Writes the image as HEIF to a file; NO with an error when it cannot be encoded or written.
- (BOOL)writeHEIFRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace
                               options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr;
/// Writes the image as 10-bit HEIF to a file; not made here, so NO and an error.
- (BOOL)writeHEIF10RepresentationOfImage:(CIImage *)image toURL:(NSURL *)url colorSpace:(CGColorSpaceRef)colorSpace
                                 options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr;
/// Writes the image as OpenEXR to a file; not made here, so NO and an error.
- (BOOL)writeOpenEXRRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url options:(NSDictionary<CIImageRepresentationOption, id> *)options
                                    error:(NSError **)errorPtr;

@end

NS_ASSUME_NONNULL_END
