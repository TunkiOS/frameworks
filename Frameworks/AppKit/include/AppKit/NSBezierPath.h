#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSGraphicsContext.h>

NS_ASSUME_NONNULL_BEGIN

/// How the ends of an open stroked line are finished.
typedef NS_ENUM(NSUInteger, NSLineCapStyle) {
    /// The line stops at its end point.
    NSLineCapStyleButt = 0,
    /// A half circle is added past the end point.
    NSLineCapStyleRound = 1,
    /// A half square is added past the end point.
    NSLineCapStyleSquare = 2,
} NS_SWIFT_NAME(NSBezierPath.LineCapStyle);

/// How two stroked segments are joined at a corner.
typedef NS_ENUM(NSUInteger, NSLineJoinStyle) {
    /// The outer edges are extended to a point, up to the miter limit.
    NSLineJoinStyleMiter = 0,
    /// The corner is rounded.
    NSLineJoinStyleRound = 1,
    /// The corner is cut off flat.
    NSLineJoinStyleBevel = 2,
} NS_SWIFT_NAME(NSBezierPath.LineJoinStyle);

/// Which points count as inside a path that crosses itself.
typedef NS_ENUM(NSUInteger, NSWindingRule) {
    /// Inside means the path winds around the point a net number of times.
    NSWindingRuleNonZero = 0,
    /// Inside means a ray from the point crosses the path an odd number of times.
    NSWindingRuleEvenOdd = 1,
} NS_SWIFT_NAME(NSBezierPath.WindingRule);

/// The kinds of step a path is made of.
typedef NS_ENUM(NSUInteger, NSBezierPathElement) {
    /// Starts a new subpath at a point.
    NSBezierPathElementMoveTo = 0,
    /// A straight line to a point.
    NSBezierPathElementLineTo = 1,
    /// A cubic curve to a point, with two control points.
    NSBezierPathElementCubicCurveTo = 2,
    /// The older name of the cubic curve step.
    NSBezierPathElementCurveTo NS_SWIFT_NAME(curveTo) = 2,
    /// Closes the subpath with a line back to its start.
    NSBezierPathElementClosePath = 3,
    /// A quadratic curve to a point, with one control point.
    NSBezierPathElementQuadraticCurveTo = 4,
} NS_SWIFT_NAME(NSBezierPath.ElementType);

/// A shape made of lines and curves, with the line style it is stroked in.
/// It is drawn in the current graphics context, which must have a
/// CoreGraphics context: the fill uses the fill color and the stroke the
/// stroke color. The path is kept as a list of steps; asking for its
/// CGPath builds one.
NS_SWIFT_UI_ACTOR
@interface NSBezierPath : NSObject <NSCopying>

/// Makes an empty path with the default line style.
- (instancetype)init;
/// Makes a path from a CoreGraphics path, with the default line style.
- (instancetype)initWithCGPath:(CGPathRef)cgPath NS_SWIFT_NAME(init(cgPath:));

/// An empty path.
+ (NSBezierPath *)bezierPath NS_SWIFT_NAME(bezierPath());
/// A closed path around the rectangle.
+ (NSBezierPath *)bezierPathWithRect:(NSRect)rect NS_SWIFT_NAME(bezierPath(rect:));
/// The initializer for the factory above, which is how Swift makes the path.
- (instancetype)initWithRect:(NSRect)rect NS_SWIFT_NAME(init(rect:));
/// A closed path around the ellipse that fits in the rectangle.
+ (NSBezierPath *)bezierPathWithOvalInRect:(NSRect)rect NS_SWIFT_NAME(bezierPath(ovalIn:));
/// The initializer for the factory above, which is how Swift makes the path.
- (instancetype)initWithOvalInRect:(NSRect)rect NS_SWIFT_NAME(init(ovalIn:));
/// A closed path around the rectangle with its corners rounded by the radii; a radius is held to half the side.
+ (NSBezierPath *)bezierPathWithRoundedRect:(NSRect)rect xRadius:(CGFloat)xRadius yRadius:(CGFloat)yRadius NS_SWIFT_NAME(bezierPath(roundedRect:xRadius:yRadius:));
/// The initializer for the factory above, which is how Swift makes the path.
- (instancetype)initWithRoundedRect:(NSRect)rect xRadius:(CGFloat)xRadius yRadius:(CGFloat)yRadius NS_SWIFT_NAME(init(roundedRect:xRadius:yRadius:));
/// Fills the rectangle with the current fill color.
+ (void)fillRect:(NSRect)rect;
/// Strokes the rectangle's outline in the stroke color with the default line width.
+ (void)strokeRect:(NSRect)rect;
/// Intersects the clip of the current context with the rectangle.
+ (void)clipRect:(NSRect)rect NS_SWIFT_NAME(clip(_:));
/// Strokes a line between two points in the stroke color with the default line width.
+ (void)strokeLineFromPoint:(NSPoint)point1 toPoint:(NSPoint)point2 NS_SWIFT_NAME(strokeLine(from:to:));

/// The line width new paths start with; 1 until changed.
@property (class) CGFloat defaultLineWidth;
/// The cap style new paths start with; butt until changed.
@property (class) NSLineCapStyle defaultLineCapStyle;
/// The join style new paths start with; miter until changed.
@property (class) NSLineJoinStyle defaultLineJoinStyle;
/// The miter limit new paths start with; 10 until changed.
@property (class) CGFloat defaultMiterLimit;
/// The flatness new paths start with; 0.6 until changed.
@property (class) CGFloat defaultFlatness;
/// The winding rule new paths start with; non-zero until changed.
@property (class) NSWindingRule defaultWindingRule;

/// Starts a subpath at the point.
- (void)moveToPoint:(NSPoint)point NS_SWIFT_NAME(move(to:));
/// Adds a line from the current point to the point.
- (void)lineToPoint:(NSPoint)point NS_SWIFT_NAME(line(to:));
/// Adds a cubic curve from the current point to the end point, bent by two control points.
- (void)curveToPoint:(NSPoint)endPoint controlPoint1:(NSPoint)controlPoint1 controlPoint2:(NSPoint)controlPoint2 NS_SWIFT_NAME(curve(to:controlPoint1:controlPoint2:));
/// Adds a quadratic curve from the current point to the end point, bent by one control point.
- (void)curveToPoint:(NSPoint)endPoint controlPoint:(NSPoint)controlPoint NS_SWIFT_NAME(curve(to:controlPoint:));
/// Closes the subpath with a line to its start.
- (void)closePath;
/// Starts a subpath at the offset from the current point.
- (void)relativeMoveToPoint:(NSPoint)point NS_SWIFT_NAME(relativeMove(to:));
/// Adds a line to the offset from the current point.
- (void)relativeLineToPoint:(NSPoint)point NS_SWIFT_NAME(relativeLine(to:));
/// Adds a cubic curve whose three points are offsets from the current point.
- (void)relativeCurveToPoint:(NSPoint)endPoint controlPoint1:(NSPoint)controlPoint1 controlPoint2:(NSPoint)controlPoint2 NS_SWIFT_NAME(relativeCurve(to:controlPoint1:controlPoint2:));
/// Takes out every step.
- (void)removeAllPoints;

/// Adds the steps of another path.
- (void)appendBezierPath:(NSBezierPath *)path NS_SWIFT_NAME(append(_:));
/// Adds a closed rectangle.
- (void)appendBezierPathWithRect:(NSRect)rect NS_SWIFT_NAME(appendRect(_:));
/// Adds a closed ellipse.
- (void)appendBezierPathWithOvalInRect:(NSRect)rect NS_SWIFT_NAME(appendOval(in:));
/// Adds a closed rounded rectangle.
- (void)appendBezierPathWithRoundedRect:(NSRect)rect xRadius:(CGFloat)xRadius yRadius:(CGFloat)yRadius NS_SWIFT_NAME(appendRoundedRect(_:xRadius:yRadius:));
/// Adds connected lines through the points; the first starts a subpath if the path is empty.
- (void)appendBezierPathWithPoints:(NSPointArray)points count:(NSInteger)count NS_SWIFT_NAME(appendPoints(_:count:));
/// Adds an arc of a circle, angles in degrees counterclockwise from the positive x axis; a line joins the current point to its start.
- (void)appendBezierPathWithArcWithCenter:(NSPoint)center radius:(CGFloat)radius startAngle:(CGFloat)startAngle endAngle:(CGFloat)endAngle clockwise:(BOOL)clockwise NS_SWIFT_NAME(appendArc(withCenter:radius:startAngle:endAngle:clockwise:));
/// Adds a counterclockwise arc of a circle.
- (void)appendBezierPathWithArcWithCenter:(NSPoint)center radius:(CGFloat)radius startAngle:(CGFloat)startAngle endAngle:(CGFloat)endAngle NS_SWIFT_NAME(appendArc(withCenter:radius:startAngle:endAngle:));
/// Adds an arc of the radius that touches the line from the current point to the first point and the line from there to the second.
- (void)appendBezierPathWithArcFromPoint:(NSPoint)point1 toPoint:(NSPoint)point2 radius:(CGFloat)radius NS_SWIFT_NAME(appendArc(from:to:radius:));

/// Moves every point through the transform.
- (void)transformUsingAffineTransform:(NSAffineTransform *)transform NS_SWIFT_NAME(transform(using:));
/// Whether the path has no steps.
@property (readonly, getter=isEmpty) BOOL empty NS_SWIFT_NAME(isEmpty);
/// Where the last step ended; the origin if the path is empty.
@property (readonly) NSPoint currentPoint;
/// The box around the drawn shape, not counting control points; the zero rectangle if empty.
@property (readonly) NSRect bounds;
/// The box around every point, control points included.
@property (readonly) NSRect controlPointBounds;
/// The number of steps.
@property (readonly) NSInteger elementCount;
/// The kind of the step at the index, with its points written to the array when it is not nil: one for move and line, three for a cubic curve, two for a quadratic, none for a close.
- (NSBezierPathElement)elementAtIndex:(NSInteger)index associatedPoints:(nullable NSPointArray)points NS_SWIFT_NAME(element(at:associatedPoints:));
/// The kind of the step at the index.
- (NSBezierPathElement)elementAtIndex:(NSInteger)index NS_SWIFT_NAME(element(at:));
/// Replaces the points of the step at the index.
- (void)setAssociatedPoints:(nullable NSPointArray)points atIndex:(NSInteger)index NS_SWIFT_NAME(setAssociatedPoints(_:at:));
/// Whether the point is inside the shape, by the winding rule; an open subpath counts as closed.
- (BOOL)containsPoint:(NSPoint)point NS_SWIFT_NAME(contains(_:));
/// The path as a CoreGraphics path. Setting it replaces the steps.
@property CGPathRef CGPath NS_SWIFT_NAME(cgPath);
/// A copy with every curve replaced by short lines, within the flatness.
@property (readonly, copy) NSBezierPath *bezierPathByFlatteningPath NS_SWIFT_NAME(flattened);
/// A copy that runs the same shape backwards.
@property (readonly, copy) NSBezierPath *bezierPathByReversingPath NS_SWIFT_NAME(reversed);

/// The width of a stroked line.
@property CGFloat lineWidth;
/// How stroked lines end.
@property NSLineCapStyle lineCapStyle;
/// How stroked segments are joined.
@property NSLineJoinStyle lineJoinStyle;
/// How long a mitered join may get, as a multiple of the line width, before it is beveled.
@property CGFloat miterLimit;
/// How far a curve may stray from its flattened lines.
@property CGFloat flatness;
/// Which rule decides what is inside.
@property NSWindingRule windingRule;
/// Sets a dash pattern: the lengths of dashes and gaps in turn, and how far into the pattern the line starts. A nil or empty pattern makes the line solid.
- (void)setLineDash:(nullable const CGFloat *)pattern count:(NSInteger)count phase:(CGFloat)phase;
/// Reads the dash pattern into the array, if it is not nil, and the phase and the count of lengths into the others.
- (void)getLineDash:(nullable CGFloat *)pattern count:(nullable NSInteger *)count phase:(nullable CGFloat *)phase;

/// Fills the shape with the current fill color.
- (void)fill;
/// Strokes the shape with the current stroke color.
- (void)stroke;
/// Intersects the current clip with the shape.
- (void)addClip;
/// Sets the clip of the current context to the shape, which can only narrow it.
- (void)setClip;

@end

/// The older caching of a path's drawing.
@interface NSBezierPath (NSBezierPathDeprecated)
/// Always NO: paths are not cached.
- (BOOL)cachesBezierPath;
/// Paths are not cached; the flag is not used.
- (void)setCachesBezierPath:(BOOL)flag;
@end

@class NSFont;
/// Paths from Core Graphics paths, relative quadratic curves and the outlines of glyphs.
@interface NSBezierPath (NSBezierPathServices)
/// A path with the steps of the Core Graphics path.
+ (NSBezierPath *)bezierPathWithCGPath:(CGPathRef)cgPath API_UNAVAILABLE(macCatalyst);
/// Adds a quadratic curve whose end and control points are offsets from the current point.
- (void)relativeCurveToPoint:(NSPoint)endPoint controlPoint:(NSPoint)controlPoint API_UNAVAILABLE(macCatalyst);
/// Adds the outline of the glyph of the font at the current point and moves the point past it.
- (void)appendBezierPathWithCGGlyph:(CGGlyph)glyph inFont:(NSFont *)font API_UNAVAILABLE(macCatalyst);
/// Adds the outlines of the glyphs of the font one after another from the current point.
- (void)appendBezierPathWithCGGlyphs:(const CGGlyph *)glyphs count:(NSInteger)count inFont:(NSFont *)font API_UNAVAILABLE(macCatalyst);
/// Adds the outline of the glyph, as the older glyph numbers give it.
- (void)appendBezierPathWithGlyph:(NSGlyph)glyph inFont:(NSFont *)font API_UNAVAILABLE(macCatalyst);
/// Adds the outlines of the glyphs, as the older glyph numbers give them.
- (void)appendBezierPathWithGlyphs:(NSGlyph *)glyphs count:(NSInteger)count inFont:(NSFont *)font API_UNAVAILABLE(macCatalyst);
/// Adds packed glyphs in the current font; with no font set for them, nothing is added.
- (void)appendBezierPathWithPackedGlyphs:(const char *)packedGlyphs API_UNAVAILABLE(macCatalyst);
/// Draws packed glyphs in the current font; with no font set for them, nothing is drawn.
+ (void)drawPackedGlyphs:(const char *)packedGlyphs atPoint:(NSPoint)point API_UNAVAILABLE(macCatalyst);
@end

/// Archiving a path.
@interface NSBezierPath (NSBezierPathCoding)
/// Paths are archived securely.
@property (class, readonly) BOOL supportsSecureCoding API_UNAVAILABLE(macCatalyst);
/// A path of the archived elements and drawing settings.
- (nullable instancetype)initWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// Writes the elements as NSSegments, and each drawing setting that is not the class's default.
- (void)encodeWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
