#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIColor.h>

NS_ASSUME_NONNULL_BEGIN

/// How an image's pixels are turned before they are shown.
typedef NS_ENUM(NSInteger, UIImageOrientation) {
    UIImageOrientationUp,
    UIImageOrientationDown,
    UIImageOrientationLeft,
    UIImageOrientationRight,
    UIImageOrientationUpMirrored,
    UIImageOrientationDownMirrored,
    UIImageOrientationLeftMirrored,
    UIImageOrientationRightMirrored,
} NS_SWIFT_NAME(UIImage.Orientation);

/// How the middle of a resizable image fills the space between its caps.
typedef NS_ENUM(NSInteger, UIImageResizingMode) {
    UIImageResizingModeTile,
    UIImageResizingModeStretch,
} NS_SWIFT_NAME(UIImage.ResizingMode);

/// Whether an image shows its own colors or is used as a stencil for the tint color.
typedef NS_ENUM(NSInteger, UIImageRenderingMode) {
    UIImageRenderingModeAutomatic,
    UIImageRenderingModeAlwaysOriginal,
    UIImageRenderingModeAlwaysTemplate,
} NS_SWIFT_NAME(UIImage.RenderingMode);

/// A picture backed by a Core Graphics image, with a scale (pixels per point)
/// and an orientation. It is immutable: every change makes a new image.
NS_SWIFT_UI_ACTOR
@interface UIImage : NSObject

- (instancetype)init;
/// An image of the pixels of a Core Graphics image, at scale 1 and upright.
- (instancetype)initWithCGImage:(CGImageRef)cgImage;
/// An image of a Core Graphics image with a scale and an orientation.
- (instancetype)initWithCGImage:(CGImageRef)cgImage scale:(CGFloat)scale orientation:(UIImageOrientation)orientation;
+ (UIImage *)imageWithCGImage:(CGImageRef)cgImage NS_SWIFT_NAME(image(from:));
+ (UIImage *)imageWithCGImage:(CGImageRef)cgImage scale:(CGFloat)scale orientation:(UIImageOrientation)orientation NS_SWIFT_NAME(image(from:scale:orientation:));

/// The image registered under a name, or nil if there is none.
+ (nullable UIImage *)imageNamed:(NSString *)name NS_SWIFT_NAME(_compatImage(named:));
/// Registers an image under a name for `imageNamed:`, replacing one of that name.
+ (void)_compatRegisterImage:(UIImage *)image named:(NSString *)name;
/// Forgets the image of a name.
+ (void)_compatUnregisterImageNamed:(NSString *)name NS_SWIFT_NAME(_compatUnregisterImageNamed(_:));

/// The size in points: the pixels divided by the scale, the sides swapped for a sideways image.
@property (nonatomic, readonly) CGSize size;
/// The pixels per point.
@property (nonatomic, readonly) CGFloat scale;
/// The Core Graphics image, in its stored orientation.
@property (nonatomic, readonly, nullable) CGImageRef CGImage CF_RETURNS_NOT_RETAINED;
/// How the stored pixels are turned for display.
@property (nonatomic, readonly) UIImageOrientation imageOrientation;
/// Whether the image shows its colors or is a stencil for a tint.
@property (nonatomic, readonly) UIImageRenderingMode renderingMode;
/// The distances from each edge of the end caps of a resizable image; zero if it is not resizable.
@property (nonatomic, readonly) UIEdgeInsets capInsets;
/// How a resizable image fills the middle.
@property (nonatomic, readonly) UIImageResizingMode resizingMode;
/// The distances from the edges of the visible content, for aligning the image.
@property (nonatomic, readonly) UIEdgeInsets alignmentRectInsets;
/// The tint color set by `imageWithTintColor:`, or nil.
@property (nonatomic, readonly, nullable) UIColor *_compatTintColor;

/// Draws the image at a point, at its own size, in the current context.
- (void)drawAtPoint:(CGPoint)point;
- (void)drawAtPoint:(CGPoint)point blendMode:(CGBlendMode)blendMode alpha:(CGFloat)alpha;
/// Draws the image scaled to a rectangle; a resizable image keeps its caps.
- (void)drawInRect:(CGRect)rect;
- (void)drawInRect:(CGRect)rect blendMode:(CGBlendMode)blendMode alpha:(CGFloat)alpha;
/// Fills a rectangle with copies of the image side by side.
- (void)drawAsPatternInRect:(CGRect)rect;

/// A copy that stretches its middle, or tiles it, between caps of the given insets.
- (UIImage *)resizableImageWithCapInsets:(UIEdgeInsets)capInsets;
- (UIImage *)resizableImageWithCapInsets:(UIEdgeInsets)capInsets resizingMode:(UIImageResizingMode)resizingMode;
/// A copy with another rendering mode.
- (UIImage *)imageWithRenderingMode:(UIImageRenderingMode)renderingMode;
/// A copy that is drawn in a color, using its alpha as a stencil.
- (UIImage *)imageWithTintColor:(UIColor *)color;
- (UIImage *)imageWithTintColor:(UIColor *)color renderingMode:(UIImageRenderingMode)renderingMode;
/// A copy with other alignment insets.
- (UIImage *)imageWithAlignmentRectInsets:(UIEdgeInsets)alignmentInsets;
/// A copy turned over around its vertical axis.
- (UIImage *)imageWithHorizontallyFlippedOrientation;

@end

NS_ASSUME_NONNULL_END
