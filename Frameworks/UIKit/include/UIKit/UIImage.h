#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIColor.h>
#import <CoreImage/CoreImage.h>

NS_ASSUME_NONNULL_BEGIN

@class UITraitCollection, UIImageAsset, UIImageConfiguration, UIImageSymbolConfiguration, UIGraphicsImageRendererFormat;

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
#if TARGET_ABI_USES_IOS_VALUES
    /// Repeats the middle at its own size.
    UIImageResizingModeTile = 0,
    /// Scales the middle to fill the space.
    UIImageResizingModeStretch = 1,
#else
    // Intel Mac Catalyst keeps the macOS numbers, where stretch comes first.
    /// Scales the middle to fill the space.
    UIImageResizingModeStretch = 0,
    /// Repeats the middle at its own size.
    UIImageResizingModeTile = 1,
#endif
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
NS_SWIFT_SENDABLE
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UIImage : NSObject <NSSecureCoding>

/// An image with no pixels and no size.
- (instancetype)init;
/// An image read from an archive: its pixels, scale, orientation and rendering mode.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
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

/// Images from Core Image, animations, baselines, configurations, assets,
/// right-to-left flipping, and images prepared for display.
@interface UIImage (UIImageExtras)

/// An image of a Core Image image at scale 1; it has no Core Graphics image.
+ (UIImage *)imageWithCIImage:(CIImage *)ciImage NS_SWIFT_NAME(image(ciImage:)) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// An image of a Core Image image at a scale and orientation.
+ (UIImage *)imageWithCIImage:(CIImage *)ciImage scale:(CGFloat)scale orientation:(UIImageOrientation)orientation NS_SWIFT_NAME(image(ciImage:scale:orientation:)) API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// The same as `imageWithCIImage:`.
- (instancetype)initWithCIImage:(CIImage *)ciImage API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The same as `imageWithCIImage:scale:orientation:`.
- (instancetype)initWithCIImage:(CIImage *)ciImage scale:(CGFloat)scale orientation:(UIImageOrientation)orientation API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// The Core Image image the image was made from, or nil.
@property (nullable, nonatomic, readonly) CIImage *CIImage API_AVAILABLE(ios(5.0), macCatalyst(13.1));

/// An image that shows the images in turn over the duration; the first
/// gives its size and pixels. Nil for no images.
+ (nullable UIImage *)animatedImageWithImages:(NSArray<UIImage *> *)images duration:(NSTimeInterval)duration API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// An animated image of the files of a name followed by 0, 1, 2 and so on
/// (or starting at 1); nil when there are none.
+ (nullable UIImage *)animatedImageNamed:(NSString *)name duration:(NSTimeInterval)duration API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The same, each image resizable with caps that tile.
+ (nullable UIImage *)animatedResizableImageNamed:(NSString *)name capInsets:(UIEdgeInsets)capInsets duration:(NSTimeInterval)duration API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The same, with a resizing mode.
+ (nullable UIImage *)animatedResizableImageNamed:(NSString *)name capInsets:(UIEdgeInsets)capInsets resizingMode:(UIImageResizingMode)resizingMode duration:(NSTimeInterval)duration API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// The frames of an animated image; nil for others.
@property (nullable, nonatomic, readonly) NSArray<UIImage *> *images API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The time all the frames take; 0 for an image that does not animate.
@property (nonatomic, readonly) NSTimeInterval duration API_AVAILABLE(ios(5.0), macCatalyst(13.1));

/// The distance of the baseline from the bottom; 0 when there is none.
@property (nonatomic, readonly) CGFloat baselineOffsetFromBottom NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Whether the image has a baseline.
@property (nonatomic, readonly) BOOL hasBaseline NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A copy with a baseline this far from the bottom.
- (UIImage *)imageWithBaselineOffsetFromBottom:(CGFloat)baselineOffset API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A copy with no baseline.
- (UIImage *)imageWithoutBaseline API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// Whether the image is a symbol.
@property (nonatomic, readonly, getter=isSymbolImage) BOOL symbolImage API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The configuration the image was made for: a symbol's, or for other
/// images one of their scale.
@property (nullable, nonatomic, copy, readonly) __kindof UIImageConfiguration *configuration API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A copy for a configuration laid over the image's own.
- (UIImage *)imageWithConfiguration:(UIImageConfiguration *)configuration API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The symbol configuration of a symbol image; nil for others.
@property (nullable, nonatomic, copy, readonly) UIImageSymbolConfiguration *symbolConfiguration API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A copy with a symbol configuration laid over the image's own.
- (nullable UIImage *)imageByApplyingSymbolConfiguration:(UIImageSymbolConfiguration *)configuration API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// The traits the image is for: its display scale.
@property (nonatomic, readonly, copy) UITraitCollection *traitCollection API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// The asset the image belongs to, made with it when it has none; nil for
/// an image of no Core Graphics image.
@property (nullable, nonatomic, readonly) UIImageAsset *imageAsset API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// A format for rendering images like this one: its scale.
@property (nonatomic, readonly) UIGraphicsImageRendererFormat *imageRendererFormat API_AVAILABLE(ios(10.0), macCatalyst(13.1));

/// A copy that views mirror in right-to-left layouts.
- (UIImage *)imageFlippedForRightToLeftLayoutDirection API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// Whether views mirror the image in right-to-left layouts.
@property (nonatomic, readonly) BOOL flipsForRightToLeftLayoutDirection API_AVAILABLE(ios(9.0), macCatalyst(13.1));

/// Whether the image holds brighter-than-white values; never here.
@property (nonatomic, assign, readonly) BOOL isHighDynamicRange API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// The image without brighter-than-white values: itself here.
- (UIImage *)imageRestrictedToStandardDynamicRange API_AVAILABLE(ios(17.0), macCatalyst(17.0));

/// A decoded copy, ready to draw.
- (nullable UIImage *)imageByPreparingForDisplay API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// Makes a decoded copy off the calling thread and hands it to the block.
- (void)prepareForDisplayWithCompletionHandler:(void (^)(UIImage *_Nullable))completionHandler NS_SWIFT_ASYNC_NAME(byPreparingForDisplay()) API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// A copy scaled to fit inside a size, at the image's scale.
- (nullable UIImage *)imageByPreparingThumbnailOfSize:(CGSize)size API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// Makes a thumbnail off the calling thread and hands it to the block.
- (void)prepareThumbnailOfSize:(CGSize)size completionHandler:(void (^)(UIImage *_Nullable))completionHandler NS_SWIFT_ASYNC_NAME(byPreparingThumbnail(ofSize:)) API_AVAILABLE(ios(15.0), macCatalyst(15.0));

/// An image of a bundle for a configuration's traits, configured by it.
+ (nullable UIImage *)imageNamed:(NSString *)name inBundle:(nullable NSBundle *)bundle withConfiguration:(nullable UIImageConfiguration *)configuration NS_SWIFT_NAME(image(named:in:with:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The same; a variable value only matters to symbols, which are not drawn here.
+ (nullable UIImage *)imageNamed:(NSString *)name inBundle:(nullable NSBundle *)bundle variableValue:(double)value withConfiguration:(nullable UIImageConfiguration *)configuration NS_SWIFT_NAME(image(named:in:variableValue:configuration:)) API_AVAILABLE(ios(16.0), macCatalyst(16.0));
/// A system symbol configured by a configuration.
+ (nullable UIImage *)systemImageNamed:(NSString *)name withConfiguration:(nullable UIImageConfiguration *)configuration NS_SWIFT_NAME(image(systemName:withConfiguration:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A system symbol for a trait collection.
+ (nullable UIImage *)systemImageNamed:(NSString *)name compatibleWithTraitCollection:(nullable UITraitCollection *)traitCollection NS_SWIFT_NAME(image(systemName:compatibleWith:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A system symbol configured by a configuration, for a variable value.
+ (nullable UIImage *)systemImageNamed:(NSString *)name variableValue:(double)value withConfiguration:(nullable UIImageConfiguration *)configuration NS_SWIFT_NAME(image(systemName:variableValue:configuration:)) API_AVAILABLE(ios(16.0), macCatalyst(16.0));

@end

/// Simple symbols the system offers as images of their own.
@interface UIImage (PreconfiguredSystemImages)
/// Three dots in a circle, for a menu of actions.
@property (class, readonly, strong) UIImage *actionsImage NS_SWIFT_NAME(actions) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A plus sign.
@property (class, readonly, strong) UIImage *addImage NS_SWIFT_NAME(add) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A minus sign.
@property (class, readonly, strong) UIImage *removeImage NS_SWIFT_NAME(remove) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A check mark.
@property (class, readonly, strong) UIImage *checkmarkImage NS_SWIFT_NAME(checkmark) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A heavier check mark.
@property (class, readonly, strong) UIImage *strokedCheckmarkImage NS_SWIFT_NAME(strokedCheckmark) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// Images passed between apps by item providers.
@interface UIImage (NSItemProvider) <NSItemProviderReading, NSItemProviderWriting>
/// The size the image should be shown at: its size in points.
@property (nonatomic, readonly) CGSize preferredPresentationSizeForItemProvider;
@end

/// The old way of making an image stretch between caps.
@interface UIImage (UIImageDeprecated)
/// A copy that stretches between caps this wide and high; the far caps take
/// all but one point of the rest.
- (UIImage *)stretchableImageWithLeftCapWidth:(NSInteger)leftCapWidth topCapHeight:(NSInteger)topCapHeight;
/// The left cap's width, from the cap insets.
@property (nonatomic, readonly) NSInteger leftCapWidth;
/// The top cap's height, from the cap insets.
@property (nonatomic, readonly) NSInteger topCapHeight;
@end

/// The image encoded as PNG, with its orientation recorded; nil if it has no pixels.
extern NSData *_Nullable UIImagePNGRepresentation(UIImage *image) NS_SWIFT_NAME(UIImage.pngData(self:));
/// The image encoded as JPEG at a quality from 0 to 1, with its orientation
/// recorded; nil if it has no pixels.
extern NSData *_Nullable UIImageJPEGRepresentation(UIImage *image, CGFloat compressionQuality) NS_SWIFT_NAME(UIImage.jpegData(self:compressionQuality:));

/// The image encoded as HEIC; nil if it has no pixels or the system cannot write HEIC.
extern NSData *_Nullable UIImageHEICRepresentation(UIImage *image) NS_SWIFT_NAME(UIImage.heicData(self:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// Saves an image to the photo library, then calls the target's selector,
/// shaped `image:didFinishSavingWithError:contextInfo:`. There is no photo
/// library here, so the call reports an error.
extern void UIImageWriteToSavedPhotosAlbum(UIImage *image, id _Nullable completionTarget, SEL _Nullable completionSelector, void *_Nullable contextInfo);

/// Whether a video file can be saved to the photo library. There is no photo
/// library here, so no file can.
extern BOOL UIVideoAtPathIsCompatibleWithSavedPhotosAlbum(NSString *videoPath) API_AVAILABLE(ios(3.1));

/// Saves a video file to the photo library, then calls the target's selector,
/// shaped `video:didFinishSavingWithError:contextInfo:`. There is no photo
/// library here, so the call reports an error.
extern void UISaveVideoAtPathToSavedPhotosAlbum(NSString *videoPath, id _Nullable completionTarget, SEL _Nullable completionSelector, void *_Nullable contextInfo) API_AVAILABLE(ios(3.1));

NS_ASSUME_NONNULL_END
