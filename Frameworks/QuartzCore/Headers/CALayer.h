#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/CATransform3D.h>
#import <QuartzCore/CAMediaTiming.h>

NS_ASSUME_NONNULL_BEGIN

@class CALayer;
@class CAAnimation;

/// The names the layer's contents can be positioned and scaled by within its bounds.
typedef NSString *CALayerContentsGravity NS_TYPED_ENUM;
/// The names of the pixel formats a layer's contents can be kept in.
typedef NSString *CALayerContentsFormat NS_TYPED_ENUM;
/// The names of the filters used to scale a layer's contents.
typedef NSString *CALayerContentsFilter NS_TYPED_ENUM;
/// The names of the curves that shape a layer's rounded corners.
typedef NSString *CALayerCornerCurve NS_TYPED_ENUM;

/// How a layer resizes when its superlayer's bounds change. The values
/// combine; a layer with none keeps its size and place.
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
};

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
};

/// Something a layer can do in answer to a change: run the action for the
/// key that changed.
@protocol CAAction
/// Carries out the action for the key on the layer, with optional arguments.
- (void)runActionForKey:(NSString *)event object:(id)anObject arguments:(nullable NSDictionary *)dict;
@end

/// What a layer asks of its delegate: to draw, to lay out, and what to do
/// when a property changes. Every method is optional.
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
/// observed or animated. The tree can be drawn into a bitmap context with
/// `renderInContext:`; nothing is shown on a screen. The timing properties
/// are those of `CAMediaTiming`: they place the layer's own time, and the
/// time its animations run on, on its superlayer's clock.
@interface CALayer : NSObject <CAMediaTiming>

/// Makes a layer with default values.
+ (instancetype)layer;
/// Makes an empty layer.
- (instancetype)init;
/// Makes a layer that copies the values of another; the layer system uses
/// this for presentation layers.
- (instancetype)initWithLayer:(id)layer;

/// The layer showing the values being presented now: a copy of this layer
/// with its running animations applied at the current time. Without
/// animations these are the model's values. The copy has no sublayers.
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
@property CGFloat contentsScale;
/// The pixel format the contents are kept in.
@property (copy) CALayerContentsFormat contentsFormat;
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
@property BOOL drawsAsynchronously;
/// Whether the layer's shadow and contents are flattened into one image before compositing.
@property BOOL shouldRasterize;
/// The scale of that image.
@property CGFloat rasterizationScale;

#pragma mark Appearance

/// The edges that are smoothed.
@property CAEdgeAntialiasingMask edgeAntialiasingMask;
/// Whether the edges are smoothed at all.
@property BOOL allowsEdgeAntialiasing;
/// Whether the layer's opacity applies to it and its sublayers as a group.
@property BOOL allowsGroupOpacity;
/// A color drawn behind the contents.
@property (nullable) CGColorRef backgroundColor;
/// The radius that rounds the corners of the background and, when clipping, the contents.
@property CGFloat cornerRadius;
/// Which corners are rounded.
@property CACornerMask maskedCorners;
/// The curve of the rounded corners.
@property (copy) CALayerCornerCurve cornerCurve;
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

/// When the layer's local time starts, in its superlayer's time.
@property CFTimeInterval beginTime;
/// How long one pass of the layer's time takes.
@property CFTimeInterval duration;
/// How fast local time runs against the superlayer's.
@property float speed;
/// An offset added to local time.
@property CFTimeInterval timeOffset;
/// How many times the layer's time repeats.
@property float repeatCount;
/// How long the layer's time repeats.
@property CFTimeInterval repeatDuration;
/// Whether each pass runs backward after the last.
@property BOOL autoreverses;
/// What the layer's time shows before it begins and after it ends.
@property (copy) CAMediaTimingFillMode fillMode;

#pragma mark Layout and display

/// Marks the layer as needing layout.
- (void)setNeedsLayout;
/// Whether it needs layout.
- (BOOL)needsLayout;
/// Lays out this layer and its sublayers if marked.
- (void)layoutIfNeeded;
/// Asks the delegate, then the layout manager, to lay out the sublayers.
- (void)layoutSublayers;
/// The size the layout manager would like; the bounds' size without one.
- (CGSize)preferredFrameSize;
/// The object that lays out the sublayers when the delegate does not.
@property (nullable, strong) id<CALayoutManager> layoutManager;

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

@end

/// Animations on a layer. An animation is copied when it is added and
/// reads its values from the layer's own time; nothing runs in the
/// background, so what an animation does shows in the presentation layer
/// and in a presentation render, made at a time of the caller's choosing.
@interface CALayer (CALayerAnimations)

/// Adds a copy of the animation under a key; an animation already under
/// that key is replaced. An animation whose begin time is zero starts at
/// the layer's current time. With a nil key the animation runs but has no
/// name to find it by.
- (void)addAnimation:(CAAnimation *)anim forKey:(nullable NSString *)key;
/// The animation added under the key, or nil.
- (nullable CAAnimation *)animationForKey:(NSString *)key;
/// Removes the animation under the key, telling its delegate it did not finish.
- (void)removeAnimationForKey:(NSString *)key;
/// Removes every animation.
- (void)removeAllAnimations;
/// The keys of the animations that are still running, oldest first, or nil
/// when there are none. An animation that has ended and is set to be
/// removed on completion is dropped, and its delegate told, when this is read.
- (nullable NSArray<NSString *> *)animationKeys;

/// Sets the clock the layers read for "now", a block that returns seconds;
/// nil goes back to the system's uptime clock. For tests, which set it to
/// move time by hand.
+ (void)_compatSetTimeSource:(nullable CFTimeInterval (^)(void))source;
/// The time on that clock now.
+ (CFTimeInterval)_compatCurrentTime;
/// A copy of this layer with its animations applied as they stand at a
/// time on that clock, rather than now.
- (nullable instancetype)_compatPresentationLayerAtTime:(CFTimeInterval)time;

@end

/// Drawing a layer tree into a context.
@interface CALayer (CALayerRendering)

/// Draws the layer and its sublayers, as they are in the model, into the
/// context. The layer's own coordinates are mapped unchanged onto the
/// context's, so its own position, anchor point, transform and geometry flip
/// are not applied, while those of its sublayers are. Animations are ignored. In order, each layer shows
/// its shadow, background, contents, sublayers and border, clipped to its
/// rounded bounds when it masks to bounds, cut by its mask, and at its
/// opacity as one group. A layer whose display is pending is displayed first.
- (void)renderInContext:(CGContextRef)ctx NS_SWIFT_NAME(render(in:));
/// Draws the tree as it stands at a time on the `_compatCurrentTime` clock:
/// every layer's running animations applied, and each copy of a replicator's
/// sublayers delayed by its instance delay.
- (void)_compatRenderPresentationInContext:(CGContextRef)ctx atTime:(CFTimeInterval)time;

@end

NS_ASSUME_NONNULL_END
