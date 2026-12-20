#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// The names of the directions a scroll layer follows ("none",
/// "vertically", "horizontally" and "both").
typedef NSString *CAScrollLayerScrollMode NS_TYPED_ENUM;

/// The layer does not scroll.
extern CAScrollLayerScrollMode const kCAScrollNone NS_SWIFT_NAME(none);
/// The layer scrolls up and down.
extern CAScrollLayerScrollMode const kCAScrollVertically NS_SWIFT_NAME(vertically);
/// The layer scrolls left and right.
extern CAScrollLayerScrollMode const kCAScrollHorizontally NS_SWIFT_NAME(horizontally);
/// The layer scrolls along both axes.
extern CAScrollLayerScrollMode const kCAScrollBoth NS_SWIFT_NAME(both);

/// A layer whose sublayers are seen through its bounds, and which scrolls
/// by moving the origin of those bounds. It clips to its bounds from the
/// start.
@interface CAScrollLayer : CALayer

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// Moves the bounds' origin to the point, along the axes the scroll mode allows.
- (void)scrollToPoint:(CGPoint)p;
/// Scrolls the least distance that brings the rectangle, given in the
/// layer's coordinates, into view, along the axes the scroll mode allows.
- (void)scrollToRect:(CGRect)r;
/// Which axes scrolling moves along; both at first.
@property (copy) CAScrollLayerScrollMode scrollMode;

@end

/// Scrolling from a layer inside a scroll layer.
@interface CALayer (CALayerScrolling)

/// Scrolls the nearest scroll layer above this one so that the point,
/// given in this layer's coordinates, is at its origin.
- (void)scrollPoint:(CGPoint)p;
/// Scrolls the nearest scroll layer above this one so that the rectangle,
/// given in this layer's coordinates, comes into view.
- (void)scrollRectToVisible:(CGRect)r;
/// The part of this layer, in its own coordinates, that no scroll layer
/// above it clips away.
@property (readonly) CGRect visibleRect;

@end

NS_ASSUME_NONNULL_END
