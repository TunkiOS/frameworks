#import <QuartzCore/CALayer.h>
#import <QuartzCore/CAEmitterCell.h>

NS_ASSUME_NONNULL_BEGIN

/// The names of the shapes particles are born within ("point", "line",
/// "rectangle", "cuboid", "circle" and "sphere").
typedef NSString *CAEmitterLayerEmitterShape NS_TYPED_ENUM;

/// Particles are born at a point.
static CAEmitterLayerEmitterShape const kCAEmitterLayerPoint NS_SWIFT_NAME(point) = @"point";
/// Particles are born along a line.
static CAEmitterLayerEmitterShape const kCAEmitterLayerLine NS_SWIFT_NAME(line) = @"line";
/// Particles are born within a rectangle.
static CAEmitterLayerEmitterShape const kCAEmitterLayerRectangle NS_SWIFT_NAME(rectangle) = @"rectangle";
/// Particles are born within a box.
static CAEmitterLayerEmitterShape const kCAEmitterLayerCuboid NS_SWIFT_NAME(cuboid) = @"cuboid";
/// Particles are born within a circle.
static CAEmitterLayerEmitterShape const kCAEmitterLayerCircle NS_SWIFT_NAME(circle) = @"circle";
/// Particles are born within a sphere.
static CAEmitterLayerEmitterShape const kCAEmitterLayerSphere NS_SWIFT_NAME(sphere) = @"sphere";
/// The names of the places on that shape particles are born ("points",
/// "outline", "surface" and "volume").
typedef NSString *CAEmitterLayerEmitterMode NS_TYPED_ENUM;

/// Particles are born at the shape's vertices.
static CAEmitterLayerEmitterMode const kCAEmitterLayerPoints NS_SWIFT_NAME(points) = @"points";
/// Particles are born along the shape's outline.
static CAEmitterLayerEmitterMode const kCAEmitterLayerOutline NS_SWIFT_NAME(outline) = @"outline";
/// Particles are born on the shape's surface.
static CAEmitterLayerEmitterMode const kCAEmitterLayerSurface NS_SWIFT_NAME(surface) = @"surface";
/// Particles are born throughout the shape.
static CAEmitterLayerEmitterMode const kCAEmitterLayerVolume NS_SWIFT_NAME(volume) = @"volume";
/// The names of the orders particles are composited in ("unordered",
/// "oldestFirst", "oldestLast", "backToFront" and "additive").
typedef NSString *CAEmitterLayerRenderMode NS_TYPED_ENUM;

/// Particles are composited in no set order.
static CAEmitterLayerRenderMode const kCAEmitterLayerUnordered NS_SWIFT_NAME(unordered) = @"unordered";
/// Older particles go underneath.
static CAEmitterLayerRenderMode const kCAEmitterLayerOldestFirst NS_SWIFT_NAME(oldestFirst) = @"oldestFirst";
/// Older particles go on top.
static CAEmitterLayerRenderMode const kCAEmitterLayerOldestLast NS_SWIFT_NAME(oldestLast) = @"oldestLast";
/// Particles are composited by depth, farthest first.
static CAEmitterLayerRenderMode const kCAEmitterLayerBackToFront NS_SWIFT_NAME(backToFront) = @"backToFront";
/// Particles' colors are added.
static CAEmitterLayerRenderMode const kCAEmitterLayerAdditive NS_SWIFT_NAME(additive) = @"additive";

/// A layer that makes particles from its cells. This class keeps the
/// emitter's settings; no particles are made or drawn.
@interface CAEmitterLayer : CALayer

/// The cells that make the particles.
@property (nullable, copy) NSArray<CAEmitterCell *> *emitterCells;
/// A multiplier for every cell's birth rate; 1 at first.
@property float birthRate;
/// A multiplier for every cell's lifetime; 1 at first.
@property float lifetime;
/// Where the emitter sits, in the layer's coordinates.
@property CGPoint emitterPosition;
/// The emitter's position along the z axis.
@property CGFloat emitterZPosition;
/// The size of the emitter's shape.
@property CGSize emitterSize;
/// The depth of the emitter's shape.
@property CGFloat emitterDepth;
/// The shape particles are born within; a point at first.
@property (copy) CAEmitterLayerEmitterShape emitterShape;
/// Where on the shape particles are born; the volume at first.
@property (copy) CAEmitterLayerEmitterMode emitterMode;
/// The order particles are composited in; unordered at first.
@property (copy) CAEmitterLayerRenderMode renderMode;
/// Whether particles keep their depth relative to one another.
@property BOOL preservesDepth;
/// A multiplier for every cell's velocity; 1 at first.
@property float velocity;
/// A multiplier for every cell's scale; 1 at first.
@property float scale;
/// A multiplier for every cell's spin; 1 at first.
@property float spin;
/// The seed of the random numbers the emitter draws from.
@property unsigned int seed;

@end

NS_ASSUME_NONNULL_END
