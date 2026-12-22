#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
@class SKPhysicsBody;
@class SKNode;
@class SKTexture;
@class SKPhysicsJoint;
NS_ASSUME_NONNULL_BEGIN
/// The physical side of a node: a shape with mass and material that the scene's physics world moves under forces and collides with other bodies. Attach it with the node's `physicsBody`.
/// Lengths are in points, while mass, force and the like use meters at 150 points to the meter.
/// See https://developer.apple.com/documentation/spritekit/skphysicsbody
SK_EXPORT @interface SKPhysicsBody : NSObject <NSCopying, NSSecureCoding>
/// A solid disc of the radius, centered on the node's origin.
+ (SKPhysicsBody *)bodyWithCircleOfRadius:(CGFloat)r;
/// A solid disc of the radius, centered on a point in the node's coordinates.
+ (SKPhysicsBody *)bodyWithCircleOfRadius:(CGFloat)r center:(CGPoint)center;
/// A solid rectangle of the size, centered on the node's origin.
+ (SKPhysicsBody *)bodyWithRectangleOfSize:(CGSize)s;
/// A solid rectangle of the size, centered on a point in the node's coordinates.
+ (SKPhysicsBody *)bodyWithRectangleOfSize:(CGSize)s center:(CGPoint)center;
/// A solid polygon from a path that must be convex and wind counterclockwise, in the node's coordinates.
+ (SKPhysicsBody *)bodyWithPolygonFromPath:(CGPathRef)path;
/// An edge: a line segment with no area or mass, which other bodies collide with but which never moves itself.
+ (SKPhysicsBody *)bodyWithEdgeFromPoint:(CGPoint)p1 toPoint:(CGPoint)p2;
/// An edge along every segment of a path, left open at its ends; the path may have any shape.
+ (SKPhysicsBody *)bodyWithEdgeChainFromPath:(CGPathRef)path;
/// An edge along a path, closed from its end back to its start; the path may have any shape.
+ (SKPhysicsBody *)bodyWithEdgeLoopFromPath:(CGPathRef)path;
/// An edge around a rectangle, such as the border of a scene that keeps bodies inside.
+ (SKPhysicsBody *)bodyWithEdgeLoopFromRect:(CGRect)rect;
/// A solid body outlining the texture's pixels that are not transparent, stretched to the size.
+ (SKPhysicsBody *)bodyWithTexture:(SKTexture*)texture size:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Like `bodyWithTexture:size:`, counting only pixels whose alpha is above the threshold, from 0 to 1.
+ (SKPhysicsBody *)bodyWithTexture:(SKTexture*)texture alphaThreshold:(float)alphaThreshold size:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// One body whose shape is all the given bodies' shapes together, each where it was defined.
+ (SKPhysicsBody *)bodyWithBodies:(NSArray<SKPhysicsBody*> *)bodies;
/// Whether the simulation moves the body. A body that is not dynamic stays where its node puts it and other bodies bounce off it. Edge bodies report YES but never move, as the system's do.
@property (nonatomic, getter = isDynamic) BOOL dynamic;
/// Whether the body's collisions are found along its whole path through a step, so a small fast body cannot pass through a thin one. Costs more time.
@property (nonatomic) BOOL usesPreciseCollisionDetection;
/// Whether forces and collisions can turn the body; YES by default.
@property (nonatomic) BOOL allowsRotation;
/// Whether the node is held at its place on its parent, as if by a pin: it may still turn unless `allowsRotation` is NO.
@property (nonatomic) BOOL pinned API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether the body has settled and the simulation has stopped moving it until something disturbs it. Setting it puts the body to sleep or wakes it.
@property (nonatomic, getter = isResting) BOOL resting;
/// How rough the body's surface is: 0 slides freely, larger values grip. 0.2 by default.
@property (nonatomic) CGFloat friction;
/// The body's electric charge, which electric and magnetic fields act on; 0 by default.
@property (nonatomic) CGFloat charge API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// How bouncy the body is: 0 loses all speed in a collision, 1 keeps it. 0.2 by default.
@property (nonatomic) CGFloat restitution;
/// How quickly the body's movement slows by itself, like air resistance; 0.1 by default.
@property (nonatomic, assign) CGFloat linearDamping;
/// How quickly the body's spin slows by itself; 0.1 by default.
@property (nonatomic, assign) CGFloat angularDamping;
/// The body's mass per area, in kilograms per square meter; 1 by default. Setting it changes the mass to match.
@property (nonatomic) CGFloat density;
/// The body's mass, in kilograms. Setting it changes the density to match.
@property (nonatomic) CGFloat mass;
/// The area of the body's shape, in square meters.
@property (nonatomic, readonly) CGFloat area;
/// Whether the world's gravity pulls on the body; YES by default. Fields still act either way.
@property (nonatomic, assign) BOOL affectedByGravity;
/// The fields that act on the body: those whose category mask shares a bit with this mask. All bits are set by default.
@property (nonatomic, assign) uint32_t fieldBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The categories the body belongs to, compared with other bodies' collision and contact masks. All bits are set by default.
@property (nonatomic, assign) uint32_t categoryBitMask;
/// The categories of bodies this body bounces off. A collision is one-sided: each body's mask decides whether it is pushed. All bits are set by default.
@property (nonatomic, assign) uint32_t collisionBitMask;
/// The categories of bodies whose touching this one is reported to the world's contact delegate; 0 by default, so nothing is reported.
@property (nonatomic, assign) uint32_t contactTestBitMask;
/// The joints in the world that link this body to others.
@property (nonatomic, readonly) NSArray<SKPhysicsJoint*> *joints;
/// The node the body is attached to, or nil.
@property (nonatomic, readonly, weak, nullable) SKNode *node;
/// How fast and in which direction the body is moving, in points per second.
@property (nonatomic) CGVector velocity;
/// How fast the body is turning, in radians per second; positive is counterclockwise.
@property (nonatomic) CGFloat angularVelocity;
/// Pushes on the body's center of mass, in newtons, for the next simulation step only. Call it every frame for a steady push.
- (void)applyForce:(CGVector)force;
/// Pushes on the body at a point in scene coordinates for the next step; away from the center of mass it also turns the body.
- (void)applyForce:(CGVector)force atPoint:(CGPoint)point;
/// Twists the body, in newton-meters, for the next simulation step only.
- (void)applyTorque:(CGFloat)torque;
/// Changes the body's momentum at once, in newton-seconds, as a kick through its center of mass.
- (void)applyImpulse:(CGVector)impulse;
/// Kicks the body at a point in scene coordinates; away from the center of mass it also changes the spin.
- (void)applyImpulse:(CGVector)impulse atPoint:(CGPoint)point;
/// Changes the body's spin at once, in newton-meter-seconds.
- (void)applyAngularImpulse:(CGFloat)impulse;
/// The bodies touching this one now.
- (NSArray<SKPhysicsBody*> *)allContactedBodies;
@end
NS_ASSUME_NONNULL_END
