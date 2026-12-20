#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// The corners of a rectangle, as a set.
typedef NS_OPTIONS(NSUInteger, UIRectCorner) {
    UIRectCornerTopLeft = 1 << 0,
    UIRectCornerTopRight = 1 << 1,
    UIRectCornerBottomLeft = 1 << 2,
    UIRectCornerBottomRight = 1 << 3,
    UIRectCornerAllCorners = ~0UL,
};

/// A Core Graphics path together with how it is filled and stroked: line
/// width, caps, joins, dashes and fill rule. Drawing goes to the current context.
NS_SWIFT_UI_ACTOR
@interface UIBezierPath : NSObject <NSCopying>

/// An empty path.
+ (instancetype)bezierPath NS_SWIFT_NAME(_compatPath());
/// A closed path of a rectangle, of an oval fitting a rectangle, and of a rectangle with rounded corners.
/// Swift has initializers for these, so the factories take names of their own there.
+ (instancetype)bezierPathWithRect:(CGRect)rect NS_SWIFT_NAME(_compatPath(rect:));
+ (instancetype)bezierPathWithOvalInRect:(CGRect)rect NS_SWIFT_NAME(_compatPath(ovalIn:));
+ (instancetype)bezierPathWithRoundedRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius NS_SWIFT_NAME(_compatPath(roundedRect:cornerRadius:));
+ (instancetype)bezierPathWithRoundedRect:(CGRect)rect byRoundingCorners:(UIRectCorner)corners cornerRadii:(CGSize)cornerRadii NS_SWIFT_NAME(_compatPath(roundedRect:byRoundingCorners:cornerRadii:));
/// An arc of a circle; clockwise is as it looks with the origin at the top left.
+ (instancetype)bezierPathWithArcCenter:(CGPoint)center radius:(CGFloat)radius startAngle:(CGFloat)startAngle endAngle:(CGFloat)endAngle clockwise:(BOOL)clockwise NS_SWIFT_NAME(_compatPath(arcCenter:radius:startAngle:endAngle:clockwise:));
/// A path with the elements of a Core Graphics path.
+ (instancetype)bezierPathWithCGPath:(CGPathRef)CGPath NS_SWIFT_NAME(_compatPath(cgPath:));

- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The path's elements; setting it copies the path.
@property (nonatomic) CGPathRef CGPath;
/// Reverses the order and direction of the path's elements.
- (UIBezierPath *)bezierPathByReversingPath;

/// Starts a new subpath at a point.
- (void)moveToPoint:(CGPoint)point;
/// Adds a straight line, a cubic curve, a quadratic curve, or an arc.
- (void)addLineToPoint:(CGPoint)point;
- (void)addCurveToPoint:(CGPoint)endPoint controlPoint1:(CGPoint)controlPoint1 controlPoint2:(CGPoint)controlPoint2;
- (void)addQuadCurveToPoint:(CGPoint)endPoint controlPoint:(CGPoint)controlPoint;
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
@property (nonatomic, readonly, getter=isEmpty) BOOL empty;
/// The smallest rectangle holding the path, control points included.
@property (nonatomic, readonly) CGRect bounds;
/// The end of the last element, or the zero point if there is none.
@property (nonatomic, readonly) CGPoint currentPoint;
/// Whether a point is inside the path, by its fill rule.
- (BOOL)containsPoint:(CGPoint)point;

/// The width of a stroke, 1 by default.
@property (nonatomic) CGFloat lineWidth;
/// How a stroke ends, and how it turns corners.
@property (nonatomic) CGLineCap lineCapStyle;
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
- (void)fillWithBlendMode:(CGBlendMode)blendMode alpha:(CGFloat)alpha;
/// Strokes the path with the current stroke color.
- (void)stroke;
- (void)strokeWithBlendMode:(CGBlendMode)blendMode alpha:(CGFloat)alpha;
/// Limits later drawing in the current context to the inside of the path.
- (void)addClip;

@end

NS_ASSUME_NONNULL_END
