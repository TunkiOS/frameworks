#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
@class SKPhysicsBody;
@class SKNode;
@class SKTexture;
@class SKPhysicsJoint;
NS_ASSUME_NONNULL_BEGIN
/// Describes the physical shape and properties of a node, which the physics simulation uses to move it and detect contact.
SK_EXPORT @interface SKPhysicsBody : NSObject <NSCopying, NSSecureCoding>
/// Creates a circular body of the given radius centered on the node's origin.
+ (SKPhysicsBody *)bodyWithCircleOfRadius:(CGFloat)r;
/// Creates a circular body of the given radius centered on the given point in the node's space.
+ (SKPhysicsBody *)bodyWithCircleOfRadius:(CGFloat)r center:(CGPoint)center;
/// Creates a rectangular body of the given size centered on the node's origin.
+ (SKPhysicsBody *)bodyWithRectangleOfSize:(CGSize)s;
/// Creates a rectangular body of the given size centered on the given point in the node's space.
+ (SKPhysicsBody *)bodyWithRectangleOfSize:(CGSize)s center:(CGPoint)center;
/// Creates a solid body from a closed convex polygon path.
+ (SKPhysicsBody *)bodyWithPolygonFromPath:(CGPathRef)path;
/// Creates an edge body: a single line segment with no volume that never moves.
+ (SKPhysicsBody *)bodyWithEdgeFromPoint:(CGPoint)p1 toPoint:(CGPoint)p2;
/// Creates an edge body following an open path, which can be concave.
+ (SKPhysicsBody *)bodyWithEdgeChainFromPath:(CGPathRef)path;
/// Creates an edge body following a path that is treated as closed, which can be concave.
+ (SKPhysicsBody *)bodyWithEdgeLoopFromPath:(CGPathRef)path;
/// Creates an edge body tracing the outline of a rectangle, useful as a boundary.
+ (SKPhysicsBody *)bodyWithEdgeLoopFromRect:(CGRect)rect;
/// Creates a body whose shape follows the opaque pixels of the texture, scaled to the given size.
+ (SKPhysicsBody *)bodyWithTexture:(SKTexture*)texture size:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates a body from a texture using only pixels whose alpha is at least the threshold, scaled to the given size.
+ (SKPhysicsBody *)bodyWithTexture:(SKTexture*)texture alphaThreshold:(float)alphaThreshold size:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates one body that combines the shapes of several bodies.
+ (SKPhysicsBody *)bodyWithBodies:(NSArray<SKPhysicsBody*> *)bodies;
/// Whether the simulation moves this body in response to forces and collisions.
@property (nonatomic, getter = isDynamic) BOOL dynamic;
/// Whether collisions are checked more carefully, to stop small fast-moving bodies from passing through others.
@property (nonatomic) BOOL usesPreciseCollisionDetection;
/// Whether forces and collisions can make the body rotate.
@property (nonatomic) BOOL allowsRotation;
/// Whether the body is fixed to its parent node at the node's position, while still being free to rotate.
@property (nonatomic) BOOL pinned API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether the body has come to rest and is not currently being moved by the simulation.
@property (nonatomic, getter = isResting) BOOL resting;
/// How much the body resists sliding against other bodies, from 0 (none) to 1.
@property (nonatomic) CGFloat friction;
/// The electric charge of the body, used by electric and magnetic fields.
@property (nonatomic) CGFloat charge API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// How much energy is kept in a collision, from 0 (no bounce) to 1.
@property (nonatomic) CGFloat restitution;
/// Resistance that gradually slows the body's linear motion, from 0 to 1.
@property (nonatomic, assign) CGFloat linearDamping;
/// Resistance that gradually slows the body's rotation, from 0 to 1.
@property (nonatomic, assign) CGFloat angularDamping;
/// The mass per unit area of the body. Changing it recalculates the mass.
@property (nonatomic) CGFloat density;
/// The mass of the body. Changing it recalculates the density.
@property (nonatomic) CGFloat mass;
/// The area covered by the body's shape.
@property (nonatomic, readonly) CGFloat area;
/// Whether the world's gravity acts on the body.
@property (nonatomic, assign) BOOL affectedByGravity;
/// Selects which physics fields affect the body: a field applies when its category mask shares a bit with this one.
@property (nonatomic, assign) uint32_t fieldBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A mask of the categories this body belongs to, used to decide which bodies collide or interact with it.
@property (nonatomic, assign) uint32_t categoryBitMask;
/// A mask of the categories of bodies that this body collides with and bounces off.
@property (nonatomic, assign) uint32_t collisionBitMask;
/// A mask of the categories of bodies whose contact with this one is reported to the contact delegate.
@property (nonatomic, assign) uint32_t contactTestBitMask;
/// The joints that currently attach this body to other bodies.
@property (nonatomic, readonly) NSArray<SKPhysicsJoint*> *joints;
/// The node that owns this body.
@property (nonatomic, readonly, weak, nullable) SKNode *node;
/// The linear velocity of the body, in points per second.
@property (nonatomic) CGVector velocity;
/// The rotational velocity of the body, in radians per second.
@property (nonatomic) CGFloat angularVelocity;
/// Applies a force to the center of the body for the next simulation step.
- (void)applyForce:(CGVector)force;
/// Applies a force at a point in the scene for the next simulation step, which may also produce rotation.
- (void)applyForce:(CGVector)force atPoint:(CGPoint)point;
/// Applies a rotational force to the body for the next simulation step.
- (void)applyTorque:(CGFloat)torque;
/// Applies an instantaneous change of momentum to the center of the body.
- (void)applyImpulse:(CGVector)impulse;
/// Applies an instantaneous change of momentum at a point in the scene, which may also produce rotation.
- (void)applyImpulse:(CGVector)impulse atPoint:(CGPoint)point;
/// Applies an instantaneous change of angular momentum to the body.
- (void)applyAngularImpulse:(CGFloat)impulse;
/// Returns the bodies currently touching this one.
- (NSArray<SKPhysicsBody*> *)allContactedBodies;
@end
NS_ASSUME_NONNULL_END
