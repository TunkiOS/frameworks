#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// The names of the kinds of gradient a layer can show ("axial",
/// "radial" and "conic").
typedef NSString *CAGradientLayerType NS_TYPED_ENUM API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));

/// Colors change along the line from the start point to the end point.
extern CAGradientLayerType const kCAGradientLayerAxial NS_SWIFT_NAME(axial) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// Colors change outward from the start point.
extern CAGradientLayerType const kCAGradientLayerRadial NS_SWIFT_NAME(radial) API_AVAILABLE(macos(10.6), ios(3.2), macCatalyst(13.1));
/// Colors change around the start point.
extern CAGradientLayerType const kCAGradientLayerConic NS_SWIFT_NAME(conic) API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.1));

/// A layer that shows a color gradient behind its sublayers. This class
/// keeps the stops and the geometry; nothing is drawn.
API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1))
@interface CAGradientLayer : CALayer

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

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
