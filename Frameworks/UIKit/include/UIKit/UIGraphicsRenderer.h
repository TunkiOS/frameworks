#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIImage.h>
#import <UIKit/UIGraphicsImageRenderer.h>
#import <UIKit/UIGraphicsRendererSubclass.h>

NS_HEADER_AUDIT_BEGIN(nullability, sendability)

/// How wide a range of colors an image renderer keeps.
typedef NS_ENUM(NSInteger, UIGraphicsImageRendererFormatRange) {
    /// The renderer decides.
    UIGraphicsImageRendererFormatRangeUnspecified API_AVAILABLE(ios(12.0), macCatalyst(13.1)) = -1,
    /// Wide color when the device can show it.
    UIGraphicsImageRendererFormatRangeAutomatic API_AVAILABLE(ios(12.0), macCatalyst(13.1)) = 0,
    /// Wide color always.
    UIGraphicsImageRendererFormatRangeExtended API_AVAILABLE(ios(12.0), macCatalyst(13.1)),
    /// Standard color only.
    UIGraphicsImageRendererFormatRangeStandard API_AVAILABLE(ios(12.0), macCatalyst(13.1)),
} NS_SWIFT_NAME(UIGraphicsImageRendererFormat.Range) API_AVAILABLE(ios(12.0), macCatalyst(13.1));

/// What a renderer needs to know about the pixels it makes.
API_AVAILABLE(ios(10.0), macCatalyst(13.1))
@interface UIGraphicsRendererFormat : NSObject <NSCopying>
/// The format a renderer uses unless told another: the screen's scale, with transparency.
+ (instancetype)defaultFormat API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// The rectangle drawing is done in, in points.
@property (nonatomic, readonly) CGRect bounds API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// The format that suits the main screen: for the base format, the same as the default.
+ (instancetype)preferredFormat API_AVAILABLE(ios(11.0), macCatalyst(13.1));
@end

/// The format of an image renderer: its scale, opacity and color range.
API_AVAILABLE(ios(10.0), macCatalyst(13.1))
@interface UIGraphicsImageRendererFormat : UIGraphicsRendererFormat
/// The format of the main screen: its scale, with transparency.
+ (instancetype)preferredFormat;
/// Pixels per point of the image made.
@property (nonatomic) CGFloat scale API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Whether the image has no transparency; an opaque image starts out black.
@property (nonatomic) BOOL opaque API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// How wide a range of colors the image keeps.
@property (nonatomic) UIGraphicsImageRendererFormatRange preferredRange API_AVAILABLE(ios(12.0), macCatalyst(13.1));
/// Whether the color range is extended; setting it picks the extended or the standard range.
@property (nonatomic) BOOL prefersExtendedRange API_DEPRECATED("Use the preferredRange property instead", ios(10.0, 12.0));
/// Whether images of the format can be brighter than white; never here.
@property (nonatomic, readonly, assign) BOOL supportsHighDynamicRange API_AVAILABLE(ios(17.0));
@end

/// Image formats made for trait collections.
@interface UIGraphicsImageRendererFormat (UIGraphicsImageRendererFormatTraits)
/// The format for a trait collection: its display scale, or the screen's when
/// it has none, and the extended range for a P3 display gamut.
+ (instancetype)formatForTraitCollection:(UITraitCollection *)traitCollection API_AVAILABLE(ios(11.0), macCatalyst(13.1));
@end

@class UIGraphicsRendererContext, UIGraphicsImageRendererContext, UITraitCollection;

/// What a renderer hands the code that draws: the Core Graphics context and some shortcuts.
API_AVAILABLE(ios(10.0), macCatalyst(13.1))
@interface UIGraphicsRendererContext : NSObject
/// The context to draw into; its origin is the top left of the bounds.
@property (nonatomic, readonly) CGContextRef CGContext API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// The format being rendered.
@property (nonatomic, readonly) UIGraphicsRendererFormat *format API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Fills a rectangle with the context's fill color.
- (void)fillRect:(CGRect)rect API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Fills a rectangle with the context's fill color in a blend mode.
- (void)fillRect:(CGRect)rect blendMode:(CGBlendMode)blendMode API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Strokes a rectangle with the context's stroke color.
- (void)strokeRect:(CGRect)rect API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Strokes a rectangle with the context's stroke color in a blend mode.
- (void)strokeRect:(CGRect)rect blendMode:(CGBlendMode)blendMode API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Limits drawing to a rectangle.
- (void)clipToRect:(CGRect)rect API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Gives the context its Core Graphics context and format; renderers call it.
- (void)_compatSetCGContext:(CGContextRef)context format:(UIGraphicsRendererFormat *)format;
@end

/// The context of an image renderer, which can also say what has been drawn so far.
API_AVAILABLE(ios(10.0), macCatalyst(13.1))
@interface UIGraphicsImageRendererContext : UIGraphicsRendererContext
/// An image of what has been drawn up to now.
@property (nonatomic, readonly) UIImage *currentImage API_AVAILABLE(ios(10.0), macCatalyst(13.1));
@end

/// The shared base of the renderers: what they draw into and in what format.
/// A renderer can be made and used on any thread.
API_AVAILABLE(ios(10.0), macCatalyst(13.1))
@interface UIGraphicsRenderer : NSObject
/// A renderer of a rectangle in the default format.
- (instancetype)initWithBounds:(CGRect)bounds API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// A renderer of a rectangle in a format.
- (instancetype)initWithBounds:(CGRect)bounds format:(UIGraphicsRendererFormat *)format NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// A copy of the format the renderer was made with.
@property (nonatomic, readonly) __kindof UIGraphicsRendererFormat *format API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Whether the renderer can make images; NO for the base and PDF renderers.
@property (nonatomic, readonly) BOOL allowsImageOutput API_AVAILABLE(ios(10.0), macCatalyst(13.1));
@end

/// What a kind of renderer provides to the shared drawing steps.
@interface UIGraphicsRenderer (UIGraphicsRendererProtected)
/// The class of the context handed to drawing code.
+ (Class)rendererContextClass API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// A new Core Graphics context for the format; the base renderer makes none.
+ (nullable CGContextRef)contextWithFormat:(UIGraphicsRendererFormat *)format CF_RETURNS_RETAINED API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Sets a new context up before the drawing code runs; the base does nothing.
+ (void)prepareCGContext:(CGContextRef)context withRendererContext:(UIGraphicsRendererContext *)rendererContext API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Makes a context, prepares it, makes it current and runs the drawing code,
/// then the completion code; NO with an error when no context can be made.
- (BOOL)runDrawingActions:(NS_NOESCAPE UIGraphicsDrawingActions)drawingActions completionActions:(nullable UIGraphicsDrawingActions)completionActions error:(NSError **)error API_AVAILABLE(ios(10.0), macCatalyst(13.1));
@end

/// Makes images by running drawing code in a bitmap of a size and format.
API_AVAILABLE(ios(10.0), macCatalyst(13.1))
@interface UIGraphicsImageRenderer : UIGraphicsRenderer
/// Not available: a renderer needs a size or bounds.
- (instancetype)init NS_UNAVAILABLE;
/// A renderer of images of a size in points, in the default format.
- (instancetype)initWithSize:(CGSize)size API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// A renderer of images of a size in a format.
- (instancetype)initWithSize:(CGSize)size format:(UIGraphicsImageRendererFormat *)format API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// The rectangle drawn in.
@property (nonatomic, readonly) CGRect bounds;
/// The format of the images.
@property (nonatomic, readonly) UIGraphicsImageRendererFormat *format;
/// Runs the drawing code in a new bitmap, which is the calling thread's current context meanwhile, and returns the image.
- (UIImage *)imageWithActions:(NS_NOESCAPE UIGraphicsImageDrawingActions)actions NS_SWIFT_NAME(image(actions:)) API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Runs the drawing code and returns the image as PNG data.
- (NSData *)PNGDataWithActions:(NS_NOESCAPE UIGraphicsImageDrawingActions)actions NS_SWIFT_NAME(pngData(actions:)) API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Runs the drawing code and returns the image as JPEG data of a quality from 0 to 1.
- (NSData *)JPEGDataWithCompressionQuality:(CGFloat)compressionQuality actions:(NS_NOESCAPE UIGraphicsImageDrawingActions)actions NS_SWIFT_NAME(jpegData(withCompressionQuality:actions:)) API_AVAILABLE(ios(10.0), macCatalyst(13.1));
@end

/// The image renderer's initializer with bounds, which takes an image format. It is
/// declared apart from the class: Swift implements it as the override of the renderer's
/// initializer, which takes any format, and a format that is not an image format gives
/// way to the default image format.
@interface UIGraphicsImageRenderer (UIGraphicsImageRendererBounds)
/// A renderer whose drawing starts at the origin of the bounds.
- (instancetype)initWithBounds:(CGRect)bounds format:(UIGraphicsImageRendererFormat *)format API_AVAILABLE(ios(10.0), macCatalyst(13.1));
@end

NS_HEADER_AUDIT_END(nullability, sendability)
