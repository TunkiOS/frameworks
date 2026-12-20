#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// The names of the rules that decide which points a path's fill covers
/// ("non-zero" and "even-odd").
typedef NSString *CAShapeLayerFillRule NS_TYPED_ENUM API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));

/// Fills points whose path winding number is not zero.
extern CAShapeLayerFillRule const kCAFillRuleNonZero NS_SWIFT_NAME(nonZero) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// Fills points a ray from them crosses the path an odd number of times.
extern CAShapeLayerFillRule const kCAFillRuleEvenOdd NS_SWIFT_NAME(evenOdd) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// The names of the shapes put on the ends of stroked lines ("butt",
/// "round" and "square").
typedef NSString *CAShapeLayerLineCap NS_TYPED_ENUM API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));

/// Ends the stroke square at the end point.
extern CAShapeLayerLineCap const kCALineCapButt NS_SWIFT_NAME(butt) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// Ends the stroke with a semicircle.
extern CAShapeLayerLineCap const kCALineCapRound NS_SWIFT_NAME(round) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// Ends the stroke square, half a line width past the end point.
extern CAShapeLayerLineCap const kCALineCapSquare NS_SWIFT_NAME(square) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// The names of the shapes put where stroked segments meet ("miter",
/// "round" and "bevel").
typedef NSString *CAShapeLayerLineJoin NS_TYPED_ENUM API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));

/// Joins segments at a sharp corner, up to the miter limit.
extern CAShapeLayerLineJoin const kCALineJoinMiter NS_SWIFT_NAME(miter) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// Joins segments with a rounded corner.
extern CAShapeLayerLineJoin const kCALineJoinRound NS_SWIFT_NAME(round) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// Joins segments with a flat cut.
extern CAShapeLayerLineJoin const kCALineJoinBevel NS_SWIFT_NAME(bevel) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));

/// A layer that shows a path, filled and stroked, over its background and
/// under its sublayers. This class keeps the path and how it is to be
/// painted; nothing is drawn.
API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1))
@interface CAShapeLayer : CALayer

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// The outline to fill and stroke, in the layer's coordinates; none at first.
@property (nullable) CGPathRef path;
/// The color the inside of the path is filled with; opaque black at first.
@property (nullable) CGColorRef fillColor;
/// How the inside of a path that crosses itself is worked out; non-zero at first.
@property (copy) CAShapeLayerFillRule fillRule;
/// The color of the stroke; none at first, so no line shows.
@property (nullable) CGColorRef strokeColor;
/// Where along the path's length the stroke starts, from 0 to 1.
@property CGFloat strokeStart;
/// Where along the path's length the stroke ends, from 0 to 1; 1 at first.
@property CGFloat strokeEnd;
/// The width of the stroke; 1 at first.
@property CGFloat lineWidth;
/// How long a mitered join may grow, as a multiple of the line width,
/// before it is cut off; 10 at first.
@property CGFloat miterLimit;
/// The shape put on the ends of the stroke; butt at first.
@property (copy) CAShapeLayerLineCap lineCap;
/// The shape put where stroked segments meet; miter at first.
@property (copy) CAShapeLayerLineJoin lineJoin;
/// How far into the dash pattern the stroke starts.
@property CGFloat lineDashPhase;
/// Alternating lengths of dash and gap, as numbers; none means a solid line.
@property (nullable, copy) NSArray<NSNumber *> *lineDashPattern;

@end

NS_ASSUME_NONNULL_END
