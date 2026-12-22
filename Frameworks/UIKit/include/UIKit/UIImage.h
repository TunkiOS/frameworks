#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIColor.h>

NS_ASSUME_NONNULL_BEGIN

@class UITraitCollection;

/// How an image's pixels are turned before they are shown.
typedef NS_ENUM(NSInteger, UIImageOrientation) {
    /// As stored.
    UIImageOrientationUp,
    /// Turned half a turn.
    UIImageOrientationDown,
    /// Turned a quarter turn counterclockwise.
    UIImageOrientationLeft,
    /// Turned a quarter turn clockwise.
    UIImageOrientationRight,
    /// Mirrored left to right.
    UIImageOrientationUpMirrored,
    /// Mirrored top to bottom.
    UIImageOrientationDownMirrored,
    /// Mirrored, then turned a quarter turn counterclockwise.
    UIImageOrientationLeftMirrored,
    /// Mirrored, then turned a quarter turn clockwise.
    UIImageOrientationRightMirrored,
} NS_SWIFT_NAME(UIImage.Orientation);

/// How the middle of a resizable image fills the space between its caps.
typedef NS_ENUM(NSInteger, UIImageResizingMode) {
    /// Repeats the middle at its own size.
    UIImageResizingModeTile,
    /// Scales the middle to fill the space.
    UIImageResizingModeStretch,
} NS_SWIFT_NAME(UIImage.ResizingMode);

/// Whether an image shows its own colors or is used as a stencil for the tint color.
typedef NS_ENUM(NSInteger, UIImageRenderingMode) {
    /// Decided by where the image is used; drawn as its own colors here
    /// unless it has a tint.
    UIImageRenderingModeAutomatic API_AVAILABLE(ios(7.0), macCatalyst(13.1)),
    /// Always its own colors.
    UIImageRenderingModeAlwaysOriginal API_AVAILABLE(ios(7.0), macCatalyst(13.1)),
    /// Always a stencil: only the alpha counts, filled with the tint color.
    UIImageRenderingModeAlwaysTemplate API_AVAILABLE(ios(7.0), macCatalyst(13.1)),
} NS_SWIFT_NAME(UIImage.RenderingMode) API_AVAILABLE(ios(7.0), macCatalyst(13.1));

/// A picture backed by a Core Graphics image, with a scale (pixels per point)
/// and an orientation. It is immutable: every change makes a new image.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UIImage : NSObject

/// An image with no pixels and no size.
- (instancetype)init;
/// An image of the pixels of a Core Graphics image, at scale 1 and upright.
- (instancetype)initWithCGImage:(CGImageRef)cgImage API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// An image of a Core Graphics image with a scale and an orientation.
- (instancetype)initWithCGImage:(CGImageRef)cgImage scale:(CGFloat)scale orientation:(UIImageOrientation)orientation API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// The same as `initWithCGImage:`.
+ (UIImage *)imageWithCGImage:(CGImageRef)cgImage NS_SWIFT_NAME(image(from:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The same as `initWithCGImage:scale:orientation:`.
+ (UIImage *)imageWithCGImage:(CGImageRef)cgImage scale:(CGFloat)scale orientation:(UIImageOrientation)orientation NS_SWIFT_NAME(image(from:scale:orientation:)) API_AVAILABLE(ios(4.0), macCatalyst(13.1));

/// The image of a name: one registered under it, else an image file of that
/// name in the main bundle, the one best for the main screen's scale. Nil
/// if there is neither.
+ (nullable UIImage *)imageNamed:(NSString *)name NS_SWIFT_NAME(_compatImage(named:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Registers an image under a name for `imageNamed:`, replacing one of that name.
+ (void)_compatRegisterImage:(UIImage *)image named:(NSString *)name;
/// Forgets the image of a name.
+ (void)_compatUnregisterImageNamed:(NSString *)name NS_SWIFT_NAME(_compatUnregisterImageNamed(_:));

/// The size in points: the pixels divided by the scale, the sides swapped for a sideways image.
@property (nonatomic, readonly) CGSize size API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The pixels per point.
@property (nonatomic, readonly) CGFloat scale API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// The Core Graphics image, in its stored orientation.
@property (nonatomic, readonly, nullable) CGImageRef CGImage CF_RETURNS_NOT_RETAINED API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// How the stored pixels are turned for display.
@property (nonatomic, readonly) UIImageOrientation imageOrientation API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Whether the image shows its colors or is a stencil for a tint.
@property (nonatomic, readonly) UIImageRenderingMode renderingMode API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The distances from each edge of the end caps of a resizable image; zero if it is not resizable.
@property (nonatomic, readonly) UIEdgeInsets capInsets API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// How a resizable image fills the middle.
@property (nonatomic, readonly) UIImageResizingMode resizingMode API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// The distances from the edges of the visible content, for aligning the image.
@property (nonatomic, readonly) UIEdgeInsets alignmentRectInsets API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// The tint color set by `imageWithTintColor:`, or nil.
@property (nonatomic, readonly, nullable) UIColor *_compatTintColor;

/// Draws the image at a point, at its own size, in the current context.
- (void)drawAtPoint:(CGPoint)point API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Draws the image at a point, at its own size, with a blend mode and an
/// opacity.
- (void)drawAtPoint:(CGPoint)point blendMode:(CGBlendMode)blendMode alpha:(CGFloat)alpha API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Draws the image scaled to a rectangle; a resizable image keeps its caps.
- (void)drawInRect:(CGRect)rect API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Draws the image scaled to a rectangle with a blend mode and an opacity.
/// A template image, or one with a tint, fills its alpha with the tint, or
/// with the fill color when it has none.
- (void)drawInRect:(CGRect)rect blendMode:(CGBlendMode)blendMode alpha:(CGFloat)alpha API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Fills a rectangle with copies of the image side by side.
- (void)drawAsPatternInRect:(CGRect)rect API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// A copy that stretches its middle, or tiles it, between caps of the given insets.
- (UIImage *)resizableImageWithCapInsets:(UIEdgeInsets)capInsets API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// A copy that tiles or stretches its middle between caps of the given
/// insets.
- (UIImage *)resizableImageWithCapInsets:(UIEdgeInsets)capInsets resizingMode:(UIImageResizingMode)resizingMode API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// A copy with another rendering mode.
- (UIImage *)imageWithRenderingMode:(UIImageRenderingMode)renderingMode API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// A copy that is drawn in a color, using its alpha as a stencil.
- (UIImage *)imageWithTintColor:(UIColor *)color API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A copy drawn in a color, with a rendering mode.
- (UIImage *)imageWithTintColor:(UIColor *)color renderingMode:(UIImageRenderingMode)renderingMode API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A copy with other alignment insets.
- (UIImage *)imageWithAlignmentRectInsets:(UIEdgeInsets)alignmentInsets API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// A copy turned over around its vertical axis.
- (UIImage *)imageWithHorizontallyFlippedOrientation API_AVAILABLE(ios(10.0), macCatalyst(13.1));

@end

/// Images read from files and data, written as PNG and JPEG, and stand-ins
/// for system symbols.
@interface UIImage (UIImageFiles)

/// The image file of a name in a bundle (the main bundle when nil), for the
/// scale and idiom of the traits given (the main screen's when nil).
+ (nullable UIImage *)imageNamed:(NSString *)name inBundle:(nullable NSBundle *)bundle compatibleWithTraitCollection:(nullable UITraitCollection *)traitCollection NS_SWIFT_NAME(image(named:in:compatibleWith:)) API_AVAILABLE(ios(8.0), macCatalyst(13.1));

/// An image read from a file in any format Image I/O reads. Its scale is
/// the one the file name gives (`@2x`, `@3x`), else 1.
+ (nullable UIImage *)imageWithContentsOfFile:(NSString *)path NS_SWIFT_NAME(image(contentsOfFile:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The same as `imageWithContentsOfFile:`.
- (nullable instancetype)initWithContentsOfFile:(NSString *)path API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// An image decoded from data, at scale 1 or the one given, turned as the
/// data's orientation says. Nil if the data is no image.
+ (nullable UIImage *)imageWithData:(NSData *)data NS_SWIFT_NAME(image(data:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// An image read from data, at the scale given.
+ (nullable UIImage *)imageWithData:(NSData *)data scale:(CGFloat)scale NS_SWIFT_NAME(image(data:scale:)) API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// The same as `imageWithData:`.
- (nullable instancetype)initWithData:(NSData *)data API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The same as `imageWithData:scale:`.
- (nullable instancetype)initWithData:(NSData *)data scale:(CGFloat)scale API_AVAILABLE(ios(6.0), macCatalyst(13.1));

/// The PNG encoder behind `UIImagePNGRepresentation`.
- (nullable NSData *)_compatPNGData;
/// The JPEG encoder, at a quality from 0 to 1.
- (nullable NSData *)_compatJPEGDataWithCompressionQuality:(CGFloat)compressionQuality;

/// A symbol image of a system name. The system's symbols are not part of
/// this library, so this gives the one the program registered under the
/// name, else nil.
+ (nullable UIImage *)systemImageNamed:(NSString *)name NS_SWIFT_NAME(image(systemName:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Registers an image to stand for a system symbol of a name.
+ (void)_compatRegisterSystemImage:(nullable UIImage *)image named:(NSString *)name;

@end

/// The image encoded as PNG, with its orientation recorded; nil if it has no pixels.
extern NSData *_Nullable UIImagePNGRepresentation(UIImage *image) NS_SWIFT_NAME(UIImage.pngData(self:));
/// The image encoded as JPEG at a quality from 0 to 1, with its orientation
/// recorded; nil if it has no pixels.
extern NSData *_Nullable UIImageJPEGRepresentation(UIImage *image, CGFloat compressionQuality) NS_SWIFT_NAME(UIImage.jpegData(self:compressionQuality:));

NS_ASSUME_NONNULL_END
