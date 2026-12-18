#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// The names of the kinds of gradient a layer can show ("axial",
/// "radial" and "conic").
typedef NSString *CAGradientLayerType NS_TYPED_ENUM;

/// A layer that shows a color gradient behind its sublayers. This class
/// keeps the stops and the geometry; nothing is drawn.
@interface CAGradientLayer : CALayer

/// The colors of the stops, in order, as color objects; none at first.
@property (nullable, copy) NSArray *colors;
/// Where each stop sits, as numbers from 0 to 1 in ascending order; with
/// none the stops are spread evenly.
@property (nullable, copy) NSArray<NSNumber *> *locations;
/// Where the gradient starts, in unit coordinates of the bounds; the top
/// middle at first.
@property CGPoint startPoint;
/// Where the gradient ends, in unit coordinates of the bounds; the bottom
/// middle at first.
@property CGPoint endPoint;
/// The kind of gradient; axial at first.
@property (copy) CAGradientLayerType type;

@end

NS_ASSUME_NONNULL_END
