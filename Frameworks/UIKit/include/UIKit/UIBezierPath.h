#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_HEADER_AUDIT_BEGIN(nullability, sendability)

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
/// width, caps, joins, dashes and fill rule. Drawing goes to the current context
/// of the calling thread; paths can be made and drawn on any thread.
API_AVAILABLE(ios(3.2), macCatalyst(13.1))
@interface UIBezierPath : NSObject <NSCopying, NSSecureCoding>

/// A path read from an archive: its outline and how it is filled and stroked.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// An empty path.
+ (instancetype)bezierPath NS_SWIFT_NAME(_compatPath()) API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// A closed path of a rectangle. Swift has initializers for these
/// factories, so they take names of their own there.
+ (instancetype)bezierPathWithRect:(CGRect)rect NS_SWIFT_NAME(_compatPath(rect:)) API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// A closed path of the oval that fits a rectangle.
+ (instancetype)bezierPathWithOvalInRect:(CGRect)rect NS_SWIFT_NAME(_compatPath(ovalIn:)) API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// A closed path of a rectangle with every corner rounded by a radius.
+ (instancetype)bezierPathWithRoundedRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius NS_SWIFT_NAME(_compatPath(roundedRect:cornerRadius:)) API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// A closed path of a rectangle with some corners rounded by the given
/// radii.
+ (instancetype)bezierPathWithRoundedRect:(CGRect)rect byRoundingCorners:(UIRectCorner)corners cornerRadii:(CGSize)cornerRadii NS_SWIFT_NAME(_compatPath(roundedRect:byRoundingCorners:cornerRadii:)) API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// An arc of a circle; clockwise is as it looks with the origin at the top left.
+ (instancetype)bezierPathWithArcCenter:(CGPoint)center radius:(CGFloat)radius startAngle:(CGFloat)startAngle endAngle:(CGFloat)endAngle clockwise:(BOOL)clockwise NS_SWIFT_NAME(_compatPath(arcCenter:radius:startAngle:endAngle:clockwise:)) API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// A path with the elements of a Core Graphics path.
+ (instancetype)bezierPathWithCGPath:(CGPathRef)CGPath NS_SWIFT_NAME(_compatPath(cgPath:)) API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// An empty path, with the default line width, styles and fill rule.
- (instancetype)init NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// The path's elements; setting it copies the path.
@property (nonatomic) CGPathRef CGPath API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Reverses the order and direction of the path's elements.
- (UIBezierPath *)bezierPathByReversingPath API_AVAILABLE(ios(6.0), macCatalyst(13.1));

/// Starts a new subpath at a point.
- (void)moveToPoint:(CGPoint)point API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Adds a straight line from the current point.
- (void)addLineToPoint:(CGPoint)point API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Adds a cubic curve from the current point, bent by two control points.
- (void)addCurveToPoint:(CGPoint)endPoint controlPoint1:(CGPoint)controlPoint1 controlPoint2:(CGPoint)controlPoint2 API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Adds a quadratic curve from the current point, bent by one control point.
- (void)addQuadCurveToPoint:(CGPoint)endPoint controlPoint:(CGPoint)controlPoint API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Adds an arc of a circle, with a line to its start if a subpath is open;
/// clockwise is as it looks with the origin at the top left.
- (void)addArcWithCenter:(CGPoint)center radius:(CGFloat)radius startAngle:(CGFloat)startAngle endAngle:(CGFloat)endAngle clockwise:(BOOL)clockwise API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Closes the current subpath with a line back to its start.
- (void)closePath API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Empties the path.
- (void)removeAllPoints API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Adds the elements of another path.
- (void)appendPath:(UIBezierPath *)bezierPath API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Moves, scales or turns every point of the path.
- (void)applyTransform:(CGAffineTransform)transform API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// Whether the path has no elements.
@property (readonly, getter=isEmpty) BOOL empty API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// The smallest rectangle holding the path, control points included.
@property (nonatomic, readonly) CGRect bounds API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// The end of the last element, or the zero point if there is none.
@property (nonatomic, readonly) CGPoint currentPoint API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Whether a point is inside the path, by its fill rule.
- (BOOL)containsPoint:(CGPoint)point API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// The width of a stroke, 1 by default.
@property (nonatomic) CGFloat lineWidth API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// How a stroke ends; butt by default.
@property (nonatomic) CGLineCap lineCapStyle API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// How a stroke turns corners; miter by default.
@property (nonatomic) CGLineJoin lineJoinStyle API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// The ratio above which a mitered join is cut off, 10 by default.
@property (nonatomic) CGFloat miterLimit API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// How closely curves are followed when they are flattened, 0.6 by default.
@property (nonatomic) CGFloat flatness API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Whether overlapping areas alternate between inside and outside.
@property (nonatomic) BOOL usesEvenOddFillRule API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Sets the dash pattern: lengths of marks and gaps in turn, and where in it a stroke starts.
- (void)setLineDash:(nullable const CGFloat *)pattern count:(NSInteger)count phase:(CGFloat)phase API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Reads the dash pattern; with a NULL pattern it just reports the count.
- (void)getLineDash:(nullable CGFloat *)pattern count:(nullable NSInteger *)count phase:(nullable CGFloat *)phase API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// Fills the path with the current fill color.
- (void)fill API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Fills the path with the current fill color, in a blend mode and with an
/// opacity.
- (void)fillWithBlendMode:(CGBlendMode)blendMode alpha:(CGFloat)alpha API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Strokes the path with the current stroke color.
- (void)stroke API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Strokes the path with the current stroke color, in a blend mode and
/// with an opacity.
- (void)strokeWithBlendMode:(CGBlendMode)blendMode alpha:(CGFloat)alpha API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Limits later drawing in the current context to the inside of the path.
- (void)addClip API_AVAILABLE(ios(3.2), macCatalyst(13.1));

@end

NS_HEADER_AUDIT_END(nullability, sendability)
