#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// The corners of a rectangle, as a set.
typedef NS_OPTIONS(NSUInteger, UIRectCorner) {
    /// The top left corner.
    UIRectCornerTopLeft = 1 << 0,
    /// The top right corner.
    UIRectCornerTopRight = 1 << 1,
    /// The bottom left corner.
    UIRectCornerBottomLeft = 1 << 2,
    /// The bottom right corner.
    UIRectCornerBottomRight = 1 << 3,
    /// Every corner.
    UIRectCornerAllCorners = ~0UL,
};

/// A Core Graphics path together with how it is filled and stroked: line
/// width, caps, joins, dashes and fill rule. Drawing goes to the current context.
NS_SWIFT_UI_ACTOR
@interface UIBezierPath : NSObject <NSCopying, NSSecureCoding>

/// A path read from an archive: its outline and how it is filled and stroked.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;

/// An empty path.
+ (instancetype)bezierPath NS_SWIFT_NAME(_compatPath());
/// A closed path of a rectangle. Swift has initializers for these
/// factories, so they take names of their own there.
+ (instancetype)bezierPathWithRect:(CGRect)rect NS_SWIFT_NAME(_compatPath(rect:));
/// A closed path of the oval that fits a rectangle.
+ (instancetype)bezierPathWithOvalInRect:(CGRect)rect NS_SWIFT_NAME(_compatPath(ovalIn:));
/// A closed path of a rectangle with every corner rounded by a radius.
+ (instancetype)bezierPathWithRoundedRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius NS_SWIFT_NAME(_compatPath(roundedRect:cornerRadius:));
/// A closed path of a rectangle with some corners rounded by the given
/// radii.
+ (instancetype)bezierPathWithRoundedRect:(CGRect)rect byRoundingCorners:(UIRectCorner)corners cornerRadii:(CGSize)cornerRadii NS_SWIFT_NAME(_compatPath(roundedRect:byRoundingCorners:cornerRadii:));
/// An arc of a circle; clockwise is as it looks with the origin at the top left.
+ (instancetype)bezierPathWithArcCenter:(CGPoint)center radius:(CGFloat)radius startAngle:(CGFloat)startAngle endAngle:(CGFloat)endAngle clockwise:(BOOL)clockwise NS_SWIFT_NAME(_compatPath(arcCenter:radius:startAngle:endAngle:clockwise:));
/// A path with the elements of a Core Graphics path.
+ (instancetype)bezierPathWithCGPath:(CGPathRef)CGPath NS_SWIFT_NAME(_compatPath(cgPath:));

/// An empty path, with the default line width, styles and fill rule.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The path's elements; setting it copies the path.
@property (nonatomic) CGPathRef CGPath;
/// Reverses the order and direction of the path's elements.
- (UIBezierPath *)bezierPathByReversingPath;

/// Starts a new subpath at a point.
- (void)moveToPoint:(CGPoint)point;
/// Adds a straight line from the current point.
- (void)addLineToPoint:(CGPoint)point;
/// Adds a cubic curve from the current point, bent by two control points.
- (void)addCurveToPoint:(CGPoint)endPoint controlPoint1:(CGPoint)controlPoint1 controlPoint2:(CGPoint)controlPoint2;
/// Adds a quadratic curve from the current point, bent by one control point.
- (void)addQuadCurveToPoint:(CGPoint)endPoint controlPoint:(CGPoint)controlPoint;
/// Adds an arc of a circle, with a line to its start if a subpath is open;
/// clockwise is as it looks with the origin at the top left.
- (void)addArcWithCenter:(CGPoint)center radius:(CGFloat)radius startAngle:(CGFloat)startAngle endAngle:(CGFloat)endAngle clockwise:(BOOL)clockwise;
/// Closes the current subpath with a line back to its start.
- (void)closePath;
/// Empties the path.
- (void)removeAllPoints;
/// Adds the elements of another path.
- (void)appendPath:(UIBezierPath *)bezierPath;
/// Moves, scales or turns every point of the path.
- (void)applyTransform:(CGAffineTransform)transform;

/// Whether the path has no elements.
@property (readonly, getter=isEmpty) BOOL empty;
/// The smallest rectangle holding the path, control points included.
@property (nonatomic, readonly) CGRect bounds;
/// The end of the last element, or the zero point if there is none.
@property (nonatomic, readonly) CGPoint currentPoint;
/// Whether a point is inside the path, by its fill rule.
- (BOOL)containsPoint:(CGPoint)point;

/// The width of a stroke, 1 by default.
@property (nonatomic) CGFloat lineWidth;
/// How a stroke ends; butt by default.
@property (nonatomic) CGLineCap lineCapStyle;
/// How a stroke turns corners; miter by default.
@property (nonatomic) CGLineJoin lineJoinStyle;
/// The ratio above which a mitered join is cut off, 10 by default.
@property (nonatomic) CGFloat miterLimit;
/// How closely curves are followed when they are flattened, 0.6 by default.
@property (nonatomic) CGFloat flatness;
/// Whether overlapping areas alternate between inside and outside.
@property (nonatomic) BOOL usesEvenOddFillRule;
/// Sets the dash pattern: lengths of marks and gaps in turn, and where in it a stroke starts.
- (void)setLineDash:(nullable const CGFloat *)pattern count:(NSInteger)count phase:(CGFloat)phase;
/// Reads the dash pattern; with a NULL pattern it just reports the count.
- (void)getLineDash:(nullable CGFloat *)pattern count:(nullable NSInteger *)count phase:(nullable CGFloat *)phase;

/// Fills the path with the current fill color.
- (void)fill;
/// Fills the path with the current fill color, in a blend mode and with an
/// opacity.
- (void)fillWithBlendMode:(CGBlendMode)blendMode alpha:(CGFloat)alpha;
/// Strokes the path with the current stroke color.
- (void)stroke;
/// Strokes the path with the current stroke color, in a blend mode and
/// with an opacity.
- (void)strokeWithBlendMode:(CGBlendMode)blendMode alpha:(CGFloat)alpha;
/// Limits later drawing in the current context to the inside of the path.
- (void)addClip;

@end

NS_ASSUME_NONNULL_END
