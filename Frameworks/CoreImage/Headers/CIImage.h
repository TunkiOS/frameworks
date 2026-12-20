#import <Foundation/Foundation.h>
#import <CoreImage/CoreImageDefines.h>
#import <CoreVideo/CoreVideo.h>
#import <ImageIO/ImageIO.h>
#import <Metal/Metal.h>

NS_ASSUME_NONNULL_BEGIN

@class CIContext, CIFilterShape, CIColor, CIFilter;

/// How the pixels of an image or bitmap are laid out in memory: the
/// components, their order and their kind.
typedef int CIFormat NS_TYPED_ENUM;

/// Four bytes a pixel: alpha, red, green, blue.
extern const CIFormat kCIFormatARGB8 NS_SWIFT_NAME(ARGB8);
/// Four bytes a pixel: blue, green, red, alpha.
extern const CIFormat kCIFormatBGRA8 NS_SWIFT_NAME(BGRA8);
/// Four bytes a pixel: red, green, blue, alpha.
extern const CIFormat kCIFormatRGBA8 NS_SWIFT_NAME(RGBA8);
/// Four bytes a pixel: red, green, blue, and a byte that is ignored.
extern const CIFormat kCIFormatRGBX8 NS_SWIFT_NAME(RGBX8);
/// Four bytes a pixel: alpha, blue, green, red.
extern const CIFormat kCIFormatABGR8 NS_SWIFT_NAME(ABGR8);
/// Four half floats a pixel: red, green, blue, alpha.
extern const CIFormat kCIFormatRGBAh NS_SWIFT_NAME(RGBAh);
/// Four 16-bit integers a pixel: red, green, blue, alpha.
extern const CIFormat kCIFormatRGBA16 NS_SWIFT_NAME(RGBA16);
/// Four 32-bit floats a pixel: red, green, blue, alpha.
extern const CIFormat kCIFormatRGBAf NS_SWIFT_NAME(RGBAf);
/// Four 16-bit integers a pixel: red, green, blue, and one that is ignored.
extern const CIFormat kCIFormatRGBX16 NS_SWIFT_NAME(RGBX16);
/// Four half floats a pixel: red, green, blue, and one that is ignored.
extern const CIFormat kCIFormatRGBXh NS_SWIFT_NAME(RGBXh);
/// Four 32-bit floats a pixel: red, green, blue, and one that is ignored.
extern const CIFormat kCIFormatRGBXf NS_SWIFT_NAME(RGBXf);
/// Ten bits each of red, green and blue in a 32-bit pixel (not read or written by this implementation).
extern const CIFormat kCIFormatRGB10 NS_SWIFT_NAME(RGB10);
/// One byte a pixel: alpha.
extern const CIFormat kCIFormatA8 NS_SWIFT_NAME(A8);
/// One 16-bit integer a pixel: alpha.
extern const CIFormat kCIFormatA16 NS_SWIFT_NAME(A16);
/// One half float a pixel: alpha.
extern const CIFormat kCIFormatAh NS_SWIFT_NAME(Ah);
/// One 32-bit float a pixel: alpha.
extern const CIFormat kCIFormatAf NS_SWIFT_NAME(Af);
/// One byte a pixel: red.
extern const CIFormat kCIFormatR8 NS_SWIFT_NAME(R8);
/// One 16-bit integer a pixel: red.
extern const CIFormat kCIFormatR16 NS_SWIFT_NAME(R16);
/// One half float a pixel: red.
extern const CIFormat kCIFormatRh NS_SWIFT_NAME(Rh);
/// One 32-bit float a pixel: red.
extern const CIFormat kCIFormatRf NS_SWIFT_NAME(Rf);
/// Two bytes a pixel: red, green.
extern const CIFormat kCIFormatRG8 NS_SWIFT_NAME(RG8);
/// Two 16-bit integers a pixel: red, green.
extern const CIFormat kCIFormatRG16 NS_SWIFT_NAME(RG16);
/// Two half floats a pixel: red, green.
extern const CIFormat kCIFormatRGh NS_SWIFT_NAME(RGh);
/// Two 32-bit floats a pixel: red, green.
extern const CIFormat kCIFormatRGf NS_SWIFT_NAME(RGf);
/// One byte a pixel: luminance.
extern const CIFormat kCIFormatL8 NS_SWIFT_NAME(L8);
/// One 16-bit integer a pixel: luminance.
extern const CIFormat kCIFormatL16 NS_SWIFT_NAME(L16);
/// One half float a pixel: luminance.
extern const CIFormat kCIFormatLh NS_SWIFT_NAME(Lh);
/// One 32-bit float a pixel: luminance.
extern const CIFormat kCIFormatLf NS_SWIFT_NAME(Lf);
/// Two bytes a pixel: luminance, alpha.
extern const CIFormat kCIFormatLA8 NS_SWIFT_NAME(LA8);
/// Two 16-bit integers a pixel: luminance, alpha.
extern const CIFormat kCIFormatLA16 NS_SWIFT_NAME(LA16);
/// Two half floats a pixel: luminance, alpha.
extern const CIFormat kCIFormatLAh NS_SWIFT_NAME(LAh);
/// Two 32-bit floats a pixel: luminance, alpha.
extern const CIFormat kCIFormatLAf NS_SWIFT_NAME(LAf);

/// The name of an option for making an image.
typedef NSString * CIImageOption NS_TYPED_ENUM;

/// Image option: apply clean aperture.
extern CIImageOption const kCIImageApplyCleanAperture;
/// Image option: apply orientation property.
extern CIImageOption const kCIImageApplyOrientationProperty;
/// Image option: auxiliary depth.
extern CIImageOption const kCIImageAuxiliaryDepth;
/// Image option: auxiliary disparity.
extern CIImageOption const kCIImageAuxiliaryDisparity;
/// Image option: auxiliary hdr gain map.
extern CIImageOption const kCIImageAuxiliaryHDRGainMap;
/// Image option: auxiliary portrait effects matte.
extern CIImageOption const kCIImageAuxiliaryPortraitEffectsMatte;
/// Image option: auxiliary semantic segmentation glasses matte.
extern CIImageOption const kCIImageAuxiliarySemanticSegmentationGlassesMatte;
/// Image option: auxiliary semantic segmentation hair matte.
extern CIImageOption const kCIImageAuxiliarySemanticSegmentationHairMatte;
/// Image option: auxiliary semantic segmentation skin matte.
extern CIImageOption const kCIImageAuxiliarySemanticSegmentationSkinMatte;
/// Image option: auxiliary semantic segmentation sky matte.
extern CIImageOption const kCIImageAuxiliarySemanticSegmentationSkyMatte;
/// Image option: auxiliary semantic segmentation teeth matte.
extern CIImageOption const kCIImageAuxiliarySemanticSegmentationTeethMatte;
/// Image option: keep the decoded pixels in memory.
extern CIImageOption const kCIImageCacheImmediately;
/// Image option: the color space the image data is in.
extern CIImageOption const kCIImageColorSpace;
/// Image option: content average light level.
extern CIImageOption const kCIImageContentAverageLightLevel;
/// Image option: content headroom.
extern CIImageOption const kCIImageContentHeadroom;
/// Image option: expand to hdr.
extern CIImageOption const kCIImageExpandToHDR;
/// Image option: sample the image with nearest-neighbor filtering.
extern CIImageOption const kCIImageNearestSampling;
/// Image option: a dictionary of metadata for the image.
extern CIImageOption const kCIImageProperties;
/// Image option: subsample factor.
extern CIImageOption const kCIImageSubsampleFactor;
/// Image option: tone map hd rto sdr.
extern CIImageOption const kCIImageToneMapHDRtoSDR;
/// Image option: type identifier hint.
extern CIImageOption const kCIImageTypeIdentifierHint;
/// Image option: use hardware acceleration.
extern CIImageOption const kCIImageUseHardwareAcceleration;

/// The name of an option for auto-adjustment.
typedef NSString * CIImageAutoAdjustmentOption NS_TYPED_ENUM;

/// Auto-adjustment option: crop.
extern CIImageAutoAdjustmentOption const kCIImageAutoAdjustCrop;
/// Auto-adjustment option: enhance.
extern CIImageAutoAdjustmentOption const kCIImageAutoAdjustEnhance;
/// Auto-adjustment option: features.
extern CIImageAutoAdjustmentOption const kCIImageAutoAdjustFeatures;
/// Auto-adjustment option: level.
extern CIImageAutoAdjustmentOption const kCIImageAutoAdjustLevel;
/// Auto-adjustment option: red eye.
extern CIImageAutoAdjustmentOption const kCIImageAutoAdjustRedEye;

/// A recipe for an image: its pixels, or the filters and transforms that make
/// them, and the rectangle (extent) it covers. An image holds no pixels until
/// a `CIContext` renders it; every method that makes a new image is cheap and
/// leaves the original alone. Coordinates run up from the lower left.
NS_SWIFT_SENDABLE
@interface CIImage : NSObject <NSSecureCoding, NSCopying>

/// Makes an image of a `CGImage`, with its lower left corner at the origin.
+ (CIImage *)imageWithCGImage:(CGImageRef)image NS_SWIFT_NAME(image(cgImage:));
/// Makes an image of a `CGImage`, with options.
+ (CIImage *)imageWithCGImage:(CGImageRef)image options:(nullable NSDictionary<CIImageOption, id> *)options NS_SWIFT_NAME(image(cgImage:options:));
/// Makes an image of the picture at an index of an image source.
+ (CIImage *)imageWithCGImageSource:(CGImageSourceRef)source index:(size_t)index options:(nullable NSDictionary<CIImageOption, id> *)dict
    NS_SWIFT_NAME(image(cgImageSource:index:options:));
/// Makes an image of a layer; layers are not read, so the image is empty.
+ (CIImage *)imageWithCGLayer:(CGLayerRef)layer NS_DEPRECATED_MAC(10_4, 10_11) NS_SWIFT_NAME(image(cgLayer:));
/// Makes an image of a layer, with options; layers are not read, so the image is empty.
+ (CIImage *)imageWithCGLayer:(CGLayerRef)layer options:(nullable NSDictionary<CIImageOption, id> *)options NS_DEPRECATED_MAC(10_4, 10_11)
    NS_SWIFT_NAME(image(cgLayer:options:));
/// Makes an image of bitmap data: rows `bytesPerRow` apart, of `size` pixels in a format, premultiplied. Data that is too
/// short, a size that is not at least one pixel or a format that is not read gives an empty image.
+ (CIImage *)imageWithBitmapData:(NSData *)data bytesPerRow:(size_t)bytesPerRow size:(CGSize)size format:(CIFormat)format
                      colorSpace:(nullable CGColorSpaceRef)colorSpace NS_SWIFT_NAME(image(bitmapData:bytesPerRow:size:format:colorSpace:));
/// Makes an image of a Metal texture; textures are not read, so this gives nil.
+ (nullable CIImage *)imageWithMTLTexture:(id<MTLTexture>)texture options:(nullable NSDictionary<CIImageOption, id> *)options
    NS_SWIFT_NAME(image(mtlTexture:options:));
/// Makes an image from the file at a URL; nil when the file cannot be read as an image.
+ (nullable CIImage *)imageWithContentsOfURL:(NSURL *)url NS_SWIFT_NAME(image(contentsOf:));
/// Makes an image from the file at a URL, with options; nil when the file cannot be read as an image.
+ (nullable CIImage *)imageWithContentsOfURL:(NSURL *)url options:(nullable NSDictionary<CIImageOption, id> *)options NS_SWIFT_NAME(image(contentsOf:options:));
/// Makes an image from encoded image data; nil when it cannot be decoded.
+ (nullable CIImage *)imageWithData:(NSData *)data NS_SWIFT_NAME(image(data:));
/// Makes an image from encoded image data, with options; nil when it cannot be decoded.
+ (nullable CIImage *)imageWithData:(NSData *)data options:(nullable NSDictionary<CIImageOption, id> *)options NS_SWIFT_NAME(image(data:options:));
/// Makes an image of a Core Video image buffer; only pixel buffers of 32-bit BGRA, ARGB or RGBA are read.
+ (CIImage *)imageWithCVImageBuffer:(CVImageBufferRef)imageBuffer NS_SWIFT_NAME(image(cvImageBuffer:));
/// Makes an image of a Core Video image buffer, with options.
+ (CIImage *)imageWithCVImageBuffer:(CVImageBufferRef)imageBuffer options:(nullable NSDictionary<CIImageOption, id> *)options
    NS_SWIFT_NAME(image(cvImageBuffer:options:));
/// Makes an image of a pixel buffer; only 32-bit BGRA, ARGB or RGBA buffers are read, and others give an empty image.
+ (CIImage *)imageWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer NS_SWIFT_NAME(image(cvPixelBuffer:));
/// Makes an image of a pixel buffer, with options.
+ (CIImage *)imageWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer options:(nullable NSDictionary<CIImageOption, id> *)options
    NS_SWIFT_NAME(image(cvPixelBuffer:options:));
/// Makes an image of one color, without edges: its extent is infinite.
+ (CIImage *)imageWithColor:(CIColor *)color NS_SWIFT_NAME(image(color:));
/// An image with nothing in it; its extent is the null rectangle.
+ (CIImage *)emptyImage NS_SWIFT_NAME(empty());

/// An infinite image of opaque black.
@property (class, strong, readonly) CIImage *blackImage NS_SWIFT_NAME(black);
/// An infinite image of opaque white.
@property (class, strong, readonly) CIImage *whiteImage NS_SWIFT_NAME(white);
/// An infinite image of opaque middle gray.
@property (class, strong, readonly) CIImage *grayImage NS_SWIFT_NAME(gray);
/// An infinite image of opaque red.
@property (class, strong, readonly) CIImage *redImage NS_SWIFT_NAME(red);
/// An infinite image of opaque green.
@property (class, strong, readonly) CIImage *greenImage NS_SWIFT_NAME(green);
/// An infinite image of opaque blue.
@property (class, strong, readonly) CIImage *blueImage NS_SWIFT_NAME(blue);
/// An infinite image of opaque cyan.
@property (class, strong, readonly) CIImage *cyanImage NS_SWIFT_NAME(cyan);
/// An infinite image of opaque magenta.
@property (class, strong, readonly) CIImage *magentaImage NS_SWIFT_NAME(magenta);
/// An infinite image of opaque yellow.
@property (class, strong, readonly) CIImage *yellowImage NS_SWIFT_NAME(yellow);
/// An infinite image of transparent black.
@property (class, strong, readonly) CIImage *clearImage NS_SWIFT_NAME(clear);

/// Makes an image of a `CGImage`, with its lower left corner at the origin.
- (instancetype)initWithCGImage:(CGImageRef)image;
/// Makes an image of a `CGImage`, with options.
- (instancetype)initWithCGImage:(CGImageRef)image options:(nullable NSDictionary<CIImageOption, id> *)options;
/// Makes an image of the picture at an index of an image source.
- (instancetype)initWithCGImageSource:(CGImageSourceRef)source index:(size_t)index options:(nullable NSDictionary<CIImageOption, id> *)dict;
/// Makes an image of a layer; layers are not read, so the image is empty.
- (instancetype)initWithCGLayer:(CGLayerRef)layer NS_DEPRECATED_MAC(10_4, 10_11, "Use initWithCGImage: instead.");
/// Makes an image of a layer, with options; layers are not read, so the image is empty.
- (instancetype)initWithCGLayer:(CGLayerRef)layer options:(nullable NSDictionary<CIImageOption, id> *)options
    NS_DEPRECATED_MAC(10_4, 10_11, "Use initWithCGImage:options instead.");
/// Makes an image from encoded image data; nil when it cannot be decoded.
- (nullable instancetype)initWithData:(NSData *)data;
/// Makes an image from encoded image data, with options; nil when it cannot be decoded.
- (nullable instancetype)initWithData:(NSData *)data options:(nullable NSDictionary<CIImageOption, id> *)options;
/// Makes an image of bitmap data; see `+imageWithBitmapData:bytesPerRow:size:format:colorSpace:`.
- (instancetype)initWithBitmapData:(NSData *)data bytesPerRow:(size_t)bytesPerRow size:(CGSize)size format:(CIFormat)format
                        colorSpace:(nullable CGColorSpaceRef)colorSpace;
/// Makes an image of a Metal texture; textures are not read, so this gives nil.
- (nullable instancetype)initWithMTLTexture:(id<MTLTexture>)texture options:(nullable NSDictionary<CIImageOption, id> *)options;
/// Makes an image from the file at a URL; nil when the file cannot be read as an image.
- (nullable instancetype)initWithContentsOfURL:(NSURL *)url;
/// Makes an image from the file at a URL, with options; nil when the file cannot be read as an image.
- (nullable instancetype)initWithContentsOfURL:(NSURL *)url options:(nullable NSDictionary<CIImageOption, id> *)options;
/// Makes an image of a Core Video image buffer; only pixel buffers of 32-bit BGRA, ARGB or RGBA are read.
- (instancetype)initWithCVImageBuffer:(CVImageBufferRef)imageBuffer;
/// Makes an image of a Core Video image buffer, with options.
- (instancetype)initWithCVImageBuffer:(CVImageBufferRef)imageBuffer options:(nullable NSDictionary<CIImageOption, id> *)options;
/// Makes an image of a pixel buffer; only 32-bit BGRA, ARGB or RGBA buffers are read, and others give an empty image.
- (instancetype)initWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer;
/// Makes an image of a pixel buffer, with options.
- (instancetype)initWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer options:(nullable NSDictionary<CIImageOption, id> *)options;
/// Makes an image of one color, without edges.
- (instancetype)initWithColor:(CIColor *)color;

/// The image moved, scaled, turned or skewed by an affine transform.
- (CIImage *)imageByApplyingTransform:(CGAffineTransform)matrix NS_SWIFT_NAME(transformed(by:));
/// The image transformed, shrunk with the high-quality method when asked.
- (CIImage *)imageByApplyingTransform:(CGAffineTransform)matrix highQualityDownsample:(BOOL)highQualityDownsample
    NS_SWIFT_NAME(transformed(by:highQualityDownsample:));
/// The image turned upright from an EXIF orientation, 1 to 8.
- (CIImage *)imageByApplyingOrientation:(int)orientation NS_SWIFT_NAME(oriented(forExifOrientation:));
/// The transform that turns the image upright from an EXIF orientation, 1 to 8.
- (CGAffineTransform)imageTransformForOrientation:(int)orientation NS_SWIFT_NAME(orientationTransform(forExifOrientation:));
/// The image turned upright from an orientation.
- (CIImage *)imageByApplyingCGOrientation:(CGImagePropertyOrientation)orientation NS_SWIFT_NAME(oriented(_:));
/// The transform that turns the image upright from an orientation.
- (CGAffineTransform)imageTransformForCGOrientation:(CGImagePropertyOrientation)orientation NS_SWIFT_NAME(orientationTransform(for:));
/// The image composited over another, by source-over.
- (CIImage *)imageByCompositingOverImage:(CIImage *)dest NS_SWIFT_NAME(composited(over:));
/// The image cut to a rectangle.
- (CIImage *)imageByCroppingToRect:(CGRect)rect NS_SWIFT_NAME(cropped(to:));
/// The image with its edge pixels repeated out to infinity.
- (CIImage *)imageByClampingToExtent NS_SWIFT_NAME(clampedToExtent());
/// The image cut to a rectangle, with the edge pixels of that rectangle repeated out to infinity.
- (CIImage *)imageByClampingToRect:(CGRect)rect NS_SWIFT_NAME(clamped(to:));
/// The image run through the filter of that name with the given inputs (the image is its input image). An empty image
/// comes back if there is no such filter or it makes no image.
- (CIImage *)imageByApplyingFilter:(NSString *)filterName withInputParameters:(nullable NSDictionary<NSString *, id> *)params
    NS_SWIFT_NAME(applyingFilter(_:parameters:));
/// The image run through the filter of that name, with its default inputs.
- (CIImage *)imageByApplyingFilter:(NSString *)filterName NS_SWIFT_NAME(applyingFilter(_:));
/// The image with its colors matched from a color space to the working space; there is no color management, so the image itself.
- (nullable CIImage *)imageByColorMatchingColorSpaceToWorkingSpace:(CGColorSpaceRef)colorSpace NS_SWIFT_NAME(matchedToWorkingSpace(from:));
/// The image with its colors matched from the working space to a color space; there is no color management, so the image itself.
- (nullable CIImage *)imageByColorMatchingWorkingSpaceToColorSpace:(CGColorSpaceRef)colorSpace NS_SWIFT_NAME(matchedFromWorkingSpace(to:));
/// The image with its color multiplied by its alpha.
- (CIImage *)imageByPremultiplyingAlpha;
/// The image with its color divided by its alpha.
- (CIImage *)imageByUnpremultiplyingAlpha;
/// The image with alpha set to one inside a rectangle.
- (CIImage *)imageBySettingAlphaOneInExtent:(CGRect)extent NS_SWIFT_NAME(settingAlphaOne(in:));
/// The image blurred by a Gaussian of a standard deviation, in pixels.
- (CIImage *)imageByApplyingGaussianBlurWithSigma:(double)sigma NS_SWIFT_NAME(applyingGaussianBlur(sigma:));
/// The image with a new dictionary of properties.
- (CIImage *)imageBySettingProperties:(NSDictionary *)properties;
/// The image sampled with linear interpolation; the image makes no difference of that, so it is returned.
- (CIImage *)imageBySamplingLinear NS_SWIFT_NAME(samplingLinear());
/// The image sampled by nearest neighbor; the image makes no difference of that, so it is returned.
- (CIImage *)imageBySamplingNearest NS_SWIFT_NAME(samplingNearest());
/// The image with an intermediate result in its pipeline; it is returned unchanged.
- (CIImage *)imageByInsertingIntermediate NS_SWIFT_NAME(insertingIntermediate());
/// The image with an intermediate result in its pipeline, cached or not; it is returned unchanged.
- (CIImage *)imageByInsertingIntermediate:(BOOL)cache NS_SWIFT_NAME(insertingIntermediate(cache:));

/// The rectangle the image covers: infinite for an image without edges, the null rectangle for an empty one.
@property (nonatomic, readonly) CGRect extent;
/// Whether every pixel is known to be opaque.
@property (nonatomic, readonly, getter=isOpaque) BOOL opaque;
/// The metadata the image was made with, or the dictionary set by `-imageBySettingProperties:`.
@property (atomic, readonly) NSDictionary<NSString *, id> *properties;
/// The area the image defines, as a shape.
@property (atomic, readonly) CIFilterShape *definition;
/// The URL the image was made from, if it was.
@property (atomic, readonly, nullable) NSURL *url;
/// The color space of the image's data, if it has one.
@property (atomic, readonly, nullable) CGColorSpaceRef colorSpace CF_RETURNS_NOT_RETAINED;
/// The headroom of the image's content: 1 for standard dynamic range.
@property (nonatomic, readonly) float contentHeadroom;
/// The average light level of the image's content, 0 if unknown.
@property (nonatomic, readonly) float contentAverageLightLevel;
/// The pixel buffer the image was made from; images are not kept as pixel buffers, so nil.
@property (nonatomic, readonly, nullable) CVPixelBufferRef pixelBuffer;
/// The `CGImage` the image was made from; nil for one that filters or transforms made.
@property (nonatomic, readonly, nullable) CGImageRef CGImage;
/// The Metal texture the image was made from; images are not kept as textures, so nil.
@property (nonatomic, readonly, nullable) id<MTLTexture> metalTexture;

/// The part of `image` that is needed to render a rectangle of this one; the rectangle itself here, as the filters
/// of this implementation read only the pixels they write.
- (CGRect)regionOfInterestForImage:(CIImage *)image inRect:(CGRect)rect;

@end

@interface CIImage (AutoAdjustment)

/// The filters that would improve the image; none are made here, so the array is empty.
- (NSArray<CIFilter *> *)autoAdjustmentFilters;
/// The filters that would improve the image with options; none are made here, so the array is empty.
- (NSArray<CIFilter *> *)autoAdjustmentFiltersWithOptions:(nullable NSDictionary<CIImageAutoAdjustmentOption, id> *)options;

@end

NS_ASSUME_NONNULL_END
