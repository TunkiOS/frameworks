#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/CATransform3D.h>
#import <QuartzCore/CABase.h>
#import <QuartzCore/CAMediaTiming.h>

NS_ASSUME_NONNULL_BEGIN

@class CALayer;
@class CAAnimation;
@class CAConstraint;

/// The names the layer's contents can be positioned and scaled by within its bounds.
typedef NSString *CALayerContentsGravity NS_TYPED_ENUM API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

/// Centered, at its own size.
extern CALayerContentsGravity const kCAGravityCenter NS_SWIFT_NAME(center) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Centered along the top edge.
extern CALayerContentsGravity const kCAGravityTop NS_SWIFT_NAME(top) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Centered along the bottom edge.
extern CALayerContentsGravity const kCAGravityBottom NS_SWIFT_NAME(bottom) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Centered along the left edge.
extern CALayerContentsGravity const kCAGravityLeft NS_SWIFT_NAME(left) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Centered along the right edge.
extern CALayerContentsGravity const kCAGravityRight NS_SWIFT_NAME(right) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// In the top left corner.
extern CALayerContentsGravity const kCAGravityTopLeft NS_SWIFT_NAME(topLeft) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// In the top right corner.
extern CALayerContentsGravity const kCAGravityTopRight NS_SWIFT_NAME(topRight) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// In the bottom left corner.
extern CALayerContentsGravity const kCAGravityBottomLeft NS_SWIFT_NAME(bottomLeft) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// In the bottom right corner.
extern CALayerContentsGravity const kCAGravityBottomRight NS_SWIFT_NAME(bottomRight) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Stretched to fill the bounds.
extern CALayerContentsGravity const kCAGravityResize NS_SWIFT_NAME(resize) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Scaled to fit within the bounds, keeping its aspect.
extern CALayerContentsGravity const kCAGravityResizeAspect NS_SWIFT_NAME(resizeAspect) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Scaled to cover the bounds, keeping its aspect.
extern CALayerContentsGravity const kCAGravityResizeAspectFill NS_SWIFT_NAME(resizeAspectFill) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// The names of the pixel formats a layer's contents can be kept in.
typedef NSString *CALayerContentsFormat NS_TYPED_ENUM API_AVAILABLE(macos(10.12), ios(10.0), macCatalyst(13.1));

/// Four 8-bit unsigned channels.
extern CALayerContentsFormat const kCAContentsFormatRGBA8Uint NS_SWIFT_NAME(RGBA8Uint) API_AVAILABLE(macos(10.12), ios(10.0), macCatalyst(13.1));
/// Four 16-bit floating-point channels.
extern CALayerContentsFormat const kCAContentsFormatRGBA16Float NS_SWIFT_NAME(RGBA16Float) API_AVAILABLE(macos(10.12), ios(10.0), macCatalyst(13.1));
/// One 8-bit unsigned channel.
extern CALayerContentsFormat const kCAContentsFormatGray8Uint NS_SWIFT_NAME(gray8Uint) API_AVAILABLE(macos(10.12), ios(10.0), macCatalyst(13.1));
/// Selects the appropriate format for drawing.
extern CALayerContentsFormat const kCAContentsFormatAutomatic NS_SWIFT_NAME(automatic)
    API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) API_UNAVAILABLE(watchos);

/// A layer's tone mapping policy.
typedef NSString *CAToneMapMode NS_TYPED_ENUM NS_SWIFT_NAME(CALayer.ToneMapMode)
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Uses the default tone mapping policy.
extern CAToneMapMode const CAToneMapModeAutomatic NS_SWIFT_NAME(automatic) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Disables tone mapping.
extern CAToneMapMode const CAToneMapModeNever NS_SWIFT_NAME(never) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Uses tone mapping where the device supports it.
extern CAToneMapMode const CAToneMapModeIfSupported NS_SWIFT_NAME(ifSupported) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);

/// The requested display brightness range.
typedef NSString *CADynamicRange NS_TYPED_ENUM NS_SWIFT_NAME(CALayer.DynamicRange)
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Uses the display's default dynamic range.
extern CADynamicRange const CADynamicRangeAutomatic NS_SWIFT_NAME(automatic) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Requests standard dynamic range.
extern CADynamicRange const CADynamicRangeStandard NS_SWIFT_NAME(standard) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Requests a limited extended dynamic range.
extern CADynamicRange const CADynamicRangeConstrainedHigh NS_SWIFT_NAME(constrainedHigh) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Requests high dynamic range.
extern CADynamicRange const CADynamicRangeHigh NS_SWIFT_NAME(high) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

/// The radii of a layer's four corners. Not part of the public SDK.
typedef struct CACornerRadii {
    /// The corner at the smallest x and the largest y.
    CGSize minXMaxY;
    /// The corner at the largest x and y.
    CGSize maxXMaxY;
    /// The corner at the largest x and the smallest y.
    CGSize maxXMinY;
    /// The corner at the smallest x and y.
    CGSize minXMinY;
} CACornerRadii;

/// The names of the filters used to scale a layer's contents.
typedef NSString *CALayerContentsFilter NS_TYPED_ENUM API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

/// Uses the nearest pixel.
extern CALayerContentsFilter const kCAFilterNearest NS_SWIFT_NAME(nearest) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Blends the nearest pixels.
extern CALayerContentsFilter const kCAFilterLinear NS_SWIFT_NAME(linear) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Blends the nearest pixels and the nearest sizes.
extern CALayerContentsFilter const kCAFilterTrilinear NS_SWIFT_NAME(trilinear) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// The names of the curves that shape a layer's rounded corners.
typedef NSString *CALayerCornerCurve NS_TYPED_ENUM API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.1));

/// Corners are circular arcs.
extern CALayerCornerCurve const kCACornerCurveCircular NS_SWIFT_NAME(circular) API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.1));
/// Corners blend smoothly into the edges.
extern CALayerCornerCurve const kCACornerCurveContinuous NS_SWIFT_NAME(continuous) API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.1));

/// The action key for a layer that has been added to a layer tree.
extern NSString * const kCAOnOrderIn API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// The action key for a layer that is about to be removed from a layer tree.
extern NSString * const kCAOnOrderOut API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// The action key for a transition on a layer.
extern NSString * const kCATransition API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

/// How a layer resizes when its superlayer's bounds change. The values
/// combine; a layer with none keeps its size and place.
API_AVAILABLE_BEGIN(macCatalyst(13.1))
typedef NS_OPTIONS(unsigned int, CAAutoresizingMask) {
    /// The layer keeps its size and place.
    kCALayerNotSizable = 0,
    /// The distance to the superlayer's left edge stretches.
    kCALayerMinXMargin NS_SWIFT_NAME(layerMinXMargin) = 1U << 0,
    /// The width stretches.
    kCALayerWidthSizable NS_SWIFT_NAME(layerWidthSizable) = 1U << 1,
    /// The distance to the superlayer's right edge stretches.
    kCALayerMaxXMargin NS_SWIFT_NAME(layerMaxXMargin) = 1U << 2,
    /// The distance to the superlayer's bottom edge stretches.
    kCALayerMinYMargin NS_SWIFT_NAME(layerMinYMargin) = 1U << 3,
    /// The height stretches.
    kCALayerHeightSizable NS_SWIFT_NAME(layerHeightSizable) = 1U << 4,
    /// The distance to the superlayer's top edge stretches.
    kCALayerMaxYMargin NS_SWIFT_NAME(layerMaxYMargin) = 1U << 5,
};

API_AVAILABLE_END

/// The edges of a layer that are smoothed when it is drawn at an angle.
typedef NS_OPTIONS(unsigned int, CAEdgeAntialiasingMask) {
    /// The left edge.
    kCALayerLeftEdge NS_SWIFT_NAME(layerLeftEdge) = 1U << 0,
    /// The right edge.
    kCALayerRightEdge NS_SWIFT_NAME(layerRightEdge) = 1U << 1,
    /// The bottom edge.
    kCALayerBottomEdge NS_SWIFT_NAME(layerBottomEdge) = 1U << 2,
    /// The top edge.
    kCALayerTopEdge NS_SWIFT_NAME(layerTopEdge) = 1U << 3,
} API_AVAILABLE(macos(10.10), ios(8.0), macCatalyst(13.1));

/// The corners that a layer's corner radius rounds.
typedef NS_OPTIONS(NSUInteger, CACornerMask) {
    /// The corner at the minimum x and minimum y.
    kCALayerMinXMinYCorner NS_SWIFT_NAME(layerMinXMinYCorner) = 1U << 0,
    /// The corner at the maximum x and minimum y.
    kCALayerMaxXMinYCorner NS_SWIFT_NAME(layerMaxXMinYCorner) = 1U << 1,
    /// The corner at the minimum x and maximum y.
    kCALayerMinXMaxYCorner NS_SWIFT_NAME(layerMinXMaxYCorner) = 1U << 2,
    /// The corner at the maximum x and maximum y.
    kCALayerMaxXMaxYCorner NS_SWIFT_NAME(layerMaxXMaxYCorner) = 1U << 3,
} API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.1));

/// Something a layer can do in answer to a change: run the action for the
/// key that changed.
API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1))
@protocol CAAction
/// Carries out the action for the key on the layer, with optional arguments.
- (void)runActionForKey:(NSString *)event object:(id)anObject arguments:(nullable NSDictionary *)dict;
@end

/// What a layer asks of its delegate: to draw, to lay out, and what to do
/// when a property changes. Every method is optional.
API_AVAILABLE(macos(10.12), ios(10.0), macCatalyst(13.1))
@protocol CALayerDelegate <NSObject>
@optional
/// Gives the delegate the chance to supply the layer's contents itself.
- (void)displayLayer:(CALayer *)layer;
/// Draws the layer's contents into the context, in the layer's coordinates.
- (void)drawLayer:(CALayer *)layer inContext:(CGContextRef)ctx;
/// Called just before the layer is drawn into a context.
- (void)layerWillDraw:(CALayer *)layer;
/// Lays out the layer's sublayers.
- (void)layoutSublayersOfLayer:(CALayer *)layer;
/// The action for a key that changed, NSNull to say there is none and stop
/// looking, or nil to let the layer look elsewhere.
- (nullable id<CAAction>)actionForLayer:(CALayer *)layer forKey:(NSString *)event;
@end

/// Null stands for "no action" in the places that look actions up, and
/// so it conforms; running it does nothing.
@interface NSNull (CAAction) <CAAction>
@end

/// An object that lays out a layer's sublayers in place of the layer's delegate.
API_AVAILABLE(macCatalyst(13.1))
@protocol CALayoutManager <NSObject>
@optional
/// Positions and sizes the sublayers of the layer.
- (void)layoutSublayersOfLayer:(CALayer *)layer;
/// The size the layer would like to have.
- (CGSize)preferredSizeOfLayer:(CALayer *)layer;
/// Notes that the layer's layout is out of date.
- (void)invalidateLayoutOfLayer:(CALayer *)layer;
@end

/// A rectangle with a position, a size, a transform and the things that
/// show in it: a background, a border, a shadow, contents. Layers form a
/// tree: each has one superlayer and any number of sublayers drawn over
/// it, in order. Setting a property asks the layer for an action first
/// (its delegate, its actions, its style), so that changes can be
/// observed or animated. This class keeps the state; it draws nothing.
API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1))
@interface CALayer : NSObject <CAMediaTiming, NSSecureCoding>

/// Makes a layer with default values.
+ (instancetype)layer;
/// Makes an empty layer.
- (instancetype)init;
/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Makes a layer that copies the values of another; the layer system uses
/// this for presentation layers.
- (instancetype)initWithLayer:(id)layer;

/// Indicates whether the value for a key should be archived.
- (BOOL)shouldArchiveValueForKey:(NSString *)key;

/// The layer showing the values being presented now. Without animations
/// these are the model's values, so this is a copy of the layer.
- (nullable instancetype)presentationLayer;
/// The layer whose values this presentation layer reflects; a model layer returns itself.
- (instancetype)modelLayer;

/// The value a property has before anything is set, for keys with a known
/// default; nil for the others.
+ (nullable id)defaultValueForKey:(NSString *)key;
/// Whether a change to the key needs the layer to be displayed again;
/// false here, for subclasses to override.
+ (BOOL)needsDisplayForKey:(NSString *)key;
/// The action used for the key when nothing else supplies one; none.
+ (nullable id<CAAction>)defaultActionForKey:(NSString *)event;

#pragma mark Geometry

/// Whether extended brightness should be used for this layer.
@property BOOL wantsExtendedDynamicRangeContent API_DEPRECATED("Use preferredDynamicRange instead", macos(14.0, 26.0), ios(17.0, 26.0)) API_UNAVAILABLE(tvos, watchos);
/// Policy for mapping content to the available display range.
@property(copy) CAToneMapMode toneMapMode API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// The layer's requested output range.
@property(copy) CADynamicRange preferredDynamicRange API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The brightness headroom of the supplied contents.
@property CGFloat contentsHeadroom API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

/// The layer's own coordinate space: origin and size.
@property CGRect bounds;
/// Where the anchor point is, in the superlayer's coordinates.
@property CGPoint position;
/// Position along the z axis; it orders overlapping sublayers.
@property CGFloat zPosition;
/// The point the layer turns and scales about, in unit coordinates of its bounds; the center at first.
@property CGPoint anchorPoint;
/// The z part of the anchor point.
@property CGFloat anchorPointZ;
/// The transform applied to the layer about its anchor point.
@property CATransform3D transform;
/// The planar part of the transform; setting it replaces the whole transform.
- (CGAffineTransform)affineTransform;
- (void)setAffineTransform:(CGAffineTransform)m;
/// The bounding box in the superlayer's coordinates, derived from bounds,
/// position, anchor point and transform. Setting it changes the bounds'
/// size and the position.
@property CGRect frame;
/// A transform applied to every sublayer, about the layer's anchor point.
@property CATransform3D sublayerTransform;
/// Whether sublayers' y axis runs the other way.
@property (getter=isGeometryFlipped) BOOL geometryFlipped;
/// Whether the layer shows when turned to face away.
@property (getter=isDoubleSided) BOOL doubleSided;
/// Whether the layer, and so its sublayers, is left out of hit tests and display.
@property (getter=isHidden) BOOL hidden;

/// How the layer resizes with its superlayer; the value is kept, and no layout uses it.
@property CAAutoresizingMask autoresizingMask;

#pragma mark Contents

/// What the layer shows: an image, normally.
@property (nullable, strong) id contents;
/// The part of the contents shown, in unit coordinates.
@property CGRect contentsRect;
/// The stretchable middle of the contents, in unit coordinates.
@property CGRect contentsCenter;
/// How the contents sit within the bounds.
@property (copy) CALayerContentsGravity contentsGravity;
/// The pixels of the contents per point.
@property CGFloat contentsScale API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(13.1));
/// The pixel format the contents are kept in.
@property (copy) CALayerContentsFormat contentsFormat API_AVAILABLE(macos(10.12), ios(10.0), macCatalyst(13.1));
/// The filter used when the contents are drawn smaller.
@property (copy) CALayerContentsFilter minificationFilter;
/// The filter used when the contents are drawn larger.
@property (copy) CALayerContentsFilter magnificationFilter;
/// A bias applied to the minification filter's choice of detail.
@property float minificationFilterBias;
/// Whether the contents have no transparency.
@property (getter=isOpaque) BOOL opaque;
/// Whether a change in the bounds' size asks for the layer to be displayed again.
@property BOOL needsDisplayOnBoundsChange;
/// Whether drawing may happen on another thread; kept, drawing is on the calling one.
@property BOOL drawsAsynchronously API_AVAILABLE(macos(10.8), ios(6.0), macCatalyst(13.1));
/// Whether the layer's shadow and contents are flattened into one image before compositing.
@property BOOL shouldRasterize;
/// The scale of that image.
@property CGFloat rasterizationScale;

#pragma mark Appearance

/// The edges that are smoothed.
@property CAEdgeAntialiasingMask edgeAntialiasingMask;
/// Whether the edges are smoothed at all.
@property BOOL allowsEdgeAntialiasing API_AVAILABLE(macos(10.10), ios(2.0), macCatalyst(13.1));
/// Whether the layer's opacity applies to it and its sublayers as a group.
@property BOOL allowsGroupOpacity API_AVAILABLE(macos(10.10), ios(2.0), macCatalyst(13.1));
/// A color drawn behind the contents.
@property (nullable) CGColorRef backgroundColor;
/// The radius that rounds the corners of the background and, when clipping, the contents.
@property CGFloat cornerRadius;
/// Which corners are rounded.
@property CACornerMask maskedCorners API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.1));
/// A radius for each corner, along the horizontal and the vertical side, which
/// takes the place of `cornerRadius` once one is set; all zero at first. Not
/// part of the public SDK.
@property CACornerRadii cornerRadii;
/// The curve of the rounded corners.
@property (copy) CALayerCornerCurve cornerCurve API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.1));
/// Expansion factor for a rounded corner's curve.
+ (CGFloat)cornerCurveExpansionFactor:(CALayerCornerCurve)curve API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);

/// The width of the border drawn inside the bounds.
@property CGFloat borderWidth;
/// The border's color.
@property (nullable) CGColorRef borderColor;
/// How opaque the layer and its sublayers are, from 0 to 1.
@property float opacity;
/// A filter that decides how the layer composites with what is behind it.
@property (nullable, strong) id compositingFilter;
/// Filters applied to the layer's contents.
@property (nullable, copy) NSArray *filters;
/// Filters applied to what is behind the layer.
@property (nullable, copy) NSArray *backgroundFilters;
/// Whether sublayers and contents are clipped to the bounds.
@property BOOL masksToBounds;
/// A layer whose alpha decides what shows of this one. The mask's superlayer is this layer.
@property (nullable, strong) CALayer *mask;

/// The shadow's color.
@property (nullable) CGColorRef shadowColor;
/// The shadow's opacity, from 0 to 1; no shadow shows at 0.
@property float shadowOpacity;
/// How far the shadow is from the layer.
@property CGSize shadowOffset;
/// How far the shadow blurs.
@property CGFloat shadowRadius;
/// The outline the shadow takes; with none, the layer's content.
@property (nullable) CGPathRef shadowPath;

#pragma mark Identity, delegate and style

/// A name for the layer, for finding it.
@property (nullable, copy) NSString *name;
/// The object asked to draw, lay out, and supply actions; not retained.
@property (nullable, weak) id<CALayerDelegate> delegate;
/// A dictionary of actions by key, looked up after the delegate.
@property (nullable, copy) NSDictionary<NSString *, id<CAAction>> *actions;
/// A dictionary of default values for properties, with an "actions" entry
/// that is searched after the layer's own actions.
@property (nullable, copy) NSDictionary *style;

/// The action for a key: the delegate's, else the layer's actions, else
/// the style's, else the class default. nil when none is found or the
/// answer was NSNull.
- (nullable id<CAAction>)actionForKey:(NSString *)event;

#pragma mark Layer tree

/// The layer this one is a sublayer of.
@property (nullable, readonly) CALayer *superlayer;
/// The sublayers, back to front; nil when there are none. Setting it
/// moves the given layers out of any other superlayer.
@property (nullable, copy) NSArray<__kindof CALayer *> *sublayers;

/// Removes the layer from its superlayer.
- (void)removeFromSuperlayer;
/// Puts a layer in front of the others.
- (void)addSublayer:(CALayer *)layer;
/// Puts a layer at an index among the sublayers.
- (void)insertSublayer:(CALayer *)layer atIndex:(unsigned)idx;
/// Puts a layer just behind a sibling.
- (void)insertSublayer:(CALayer *)layer below:(nullable CALayer *)sibling;
/// Puts a layer just in front of a sibling.
- (void)insertSublayer:(CALayer *)layer above:(nullable CALayer *)sibling;
/// Swaps a sublayer for another layer, which takes its place. Raises an
/// exception when the first is not a sublayer.
- (void)replaceSublayer:(CALayer *)oldLayer with:(CALayer *)newLayer;

#pragma mark Coordinates and hit testing

/// A point in this layer's coordinates, in another's; nil stands for the root of this layer's tree.
- (CGPoint)convertPoint:(CGPoint)p toLayer:(nullable CALayer *)l;
/// A point in another layer's coordinates, in this one's.
- (CGPoint)convertPoint:(CGPoint)p fromLayer:(nullable CALayer *)l;
/// A rectangle in this layer's coordinates, in another's.
- (CGRect)convertRect:(CGRect)r toLayer:(nullable CALayer *)l;
/// A rectangle in another layer's coordinates, in this one's.
- (CGRect)convertRect:(CGRect)r fromLayer:(nullable CALayer *)l;
/// A time in this layer's time, in another's, through the speed, offset and begin time of each layer between.
- (CFTimeInterval)convertTime:(CFTimeInterval)t toLayer:(nullable CALayer *)l;
/// A time in another layer's time, in this one's.
- (CFTimeInterval)convertTime:(CFTimeInterval)t fromLayer:(nullable CALayer *)l;

/// Whether a point, in this layer's coordinates, is inside its bounds.
- (BOOL)containsPoint:(CGPoint)p;
/// The frontmost layer, this one or a descendant, that is visible and
/// contains a point given in the superlayer's coordinates; nil if none.
- (nullable CALayer *)hitTest:(CGPoint)p;

#pragma mark Timing

// The layer's own time is set by the CAMediaTiming properties it adopts:
// beginTime, duration, speed, timeOffset, repeatCount, repeatDuration,
// autoreverses and fillMode.

#pragma mark Animations

/// Runs a copy of an animation on the layer under a key; an animation
/// already under that key is replaced. An animation whose begin time is
/// zero starts now, in the layer's time. With no key the animation runs
/// but is not listed in animationKeys.
- (void)addAnimation:(CAAnimation *)anim forKey:(nullable NSString *)key;
/// The animation running under a key, or nil.
- (nullable CAAnimation *)animationForKey:(NSString *)key;
/// Stops the animation under a key.
- (void)removeAnimationForKey:(NSString *)key;
/// Stops every animation.
- (void)removeAllAnimations;
/// The keys the animations were added with, in the order added; nil when none was.
- (nullable NSArray<NSString *> *)animationKeys;

/// The presentation layer as it is at a time in this layer's own time (the
/// time the begin times of its animations are in), for a program that
/// wants a chosen instant and not the present one.
- (nullable instancetype)_compatPresentationLayerAtTime:(CFTimeInterval)time;
/// Tells the delegates of the animations that have begun or ended by a time
/// in the layer's own time, and removes those that ended and are set to be
/// removed on completion; the layer system does this itself as time passes.
- (void)_compatRunAnimationEventsAtTime:(CFTimeInterval)time;
/// Stops the animations that have ended by a time in the layer's own time
/// and are set to be removed on completion; returns how many it stopped.
- (NSInteger)_compatRemoveFinishedAnimationsAtTime:(CFTimeInterval)time;

#pragma mark Layout and display

/// Marks the layer as needing layout.
- (void)setNeedsLayout;
/// Whether it needs layout.
- (BOOL)needsLayout;
/// Lays out this layer and its sublayers if marked.
- (void)layoutIfNeeded;
/// Asks the delegate, then the layout manager, to lay out the sublayers.
- (void)layoutSublayers;

/// Resizes the layer's sublayers after its bounds size changes.
- (void)resizeSublayersWithOldSize:(CGSize)size API_AVAILABLE(macCatalyst(13.1)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Resizes this layer using its autoresizing mask and the previous parent size.
- (void)resizeWithOldSuperlayerSize:(CGSize)size API_AVAILABLE(macCatalyst(13.1)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// The size the layout manager would like; the bounds' size without one.
- (CGSize)preferredFrameSize;
/// The object that lays out the sublayers when the delegate does not.
@property (nullable, strong) id<CALayoutManager> layoutManager;

/// Whether the layer has been committed: it joined a layer tree and a
/// transaction has ended, or the main queue has turned, since. A layer that
/// has not been committed starts no implicit animations.
- (BOOL)hasBeenCommitted;
/// Whether the first row of the layer's contents is at its least y: on iOS and
/// Mac Catalyst, and not on macOS, turned round by each flipped geometry from
/// this layer up.
- (BOOL)contentsAreFlipped;

/// Marks the contents as out of date.
- (void)setNeedsDisplay;
/// Marks a part of the contents as out of date.
- (void)setNeedsDisplayInRect:(CGRect)r NS_SWIFT_NAME(setNeedsDisplay(_:));
/// Whether it needs display.
- (BOOL)needsDisplay;
/// Displays if marked.
- (void)displayIfNeeded;
/// Makes the contents: the delegate's displayLayer:, or else an image
/// drawn through drawInContext: when the delegate or a subclass draws.
- (void)display;
/// Draws into the context by asking the delegate; subclasses override this.
- (void)drawInContext:(CGContextRef)ctx;

/// Draws the layer and its sublayers into the context, in the layer's own
/// coordinates and with the values they show now: backgrounds, borders,
/// rounded corners, images and what the delegate or a subclass draws. Each
/// layer's opacity, shadow and mask apply to it and its sublayers as a whole.
/// The shadow is cast by what is drawn (`shadowPath` is not used); its offset
/// and blur follow the layers' transforms but not the context's. Like the
/// system's, it leaves out the layer's own transform and superlayers. Unlike
/// the system's, it draws what the screen shows: the corners that are masked,
/// `CAFilter` filters, and what is behind a `CABackdropLayer`, which here is
/// what the tree and the context hold before it.
- (void)renderInContext:(CGContextRef)ctx;
/// Draws what a subclass keeps beyond a layer's own values, over the
/// layer's background and contents, for rendering. Layers draw nothing here.
- (void)_compatDrawOwnContentsInContext:(CGContextRef)ctx;

@end

/// What a program that draws layers by itself, as UIKit does, needs to draw
/// them as `renderInContext:` does. Not part of the SDK.
@interface CALayer (CompatDrawing)

/// The outline of a rectangle with the layer's corners, their radii and their
/// curve, or, where `inset` is not 0, of the rectangle that much inside it.
- (CGPathRef)_compatOutlineInRect:(CGRect)rect inset:(CGFloat)inset CF_RETURNS_NOT_RETAINED;
/// Draws the layer's border inside its bounds.
- (void)_compatDrawBorderInContext:(CGContextRef)ctx;
/// How the layer and what is in it are laid over what is behind them, by the
/// name of its compositing filter; normal without one.
@property (readonly) CGBlendMode _compatBlendMode;

@end

NS_ASSUME_NONNULL_END
