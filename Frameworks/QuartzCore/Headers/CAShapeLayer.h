#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// The names of the rules that decide which points a path's fill covers
/// ("non-zero" and "even-odd").
typedef NSString *CAShapeLayerFillRule NS_TYPED_ENUM;
/// The names of the shapes put on the ends of stroked lines ("butt",
/// "round" and "square").
typedef NSString *CAShapeLayerLineCap NS_TYPED_ENUM;
/// The names of the shapes put where stroked segments meet ("miter",
/// "round" and "bevel").
typedef NSString *CAShapeLayerLineJoin NS_TYPED_ENUM;

/// A layer that shows a path, filled and stroked, over its background and
/// under its sublayers. This class keeps the path and how it is to be
/// painted; nothing is drawn.
@interface CAShapeLayer : CALayer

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
