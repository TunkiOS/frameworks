#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
@class SKPhysicsBody;
@class SKNode;
@class SKTexture;
@class SKPhysicsJoint;
NS_ASSUME_NONNULL_BEGIN
/// The physics body class.
SK_EXPORT @interface SKPhysicsBody : NSObject <NSCopying, NSSecureCoding>
/// Class method: body with circle of radius.
+ (SKPhysicsBody *)bodyWithCircleOfRadius:(CGFloat)r;
/// Class method: body with circle of radius center.
+ (SKPhysicsBody *)bodyWithCircleOfRadius:(CGFloat)r center:(CGPoint)center;
/// Class method: body with rectangle of size.
+ (SKPhysicsBody *)bodyWithRectangleOfSize:(CGSize)s;
/// Class method: body with rectangle of size center.
+ (SKPhysicsBody *)bodyWithRectangleOfSize:(CGSize)s center:(CGPoint)center;
/// Class method: body with polygon from path.
+ (SKPhysicsBody *)bodyWithPolygonFromPath:(CGPathRef)path;
/// Class method: body with edge from point to point.
+ (SKPhysicsBody *)bodyWithEdgeFromPoint:(CGPoint)p1 toPoint:(CGPoint)p2;
/// Class method: body with edge chain from path.
+ (SKPhysicsBody *)bodyWithEdgeChainFromPath:(CGPathRef)path;
/// Class method: body with edge loop from path.
+ (SKPhysicsBody *)bodyWithEdgeLoopFromPath:(CGPathRef)path;
/// Class method: body with edge loop from rect.
+ (SKPhysicsBody *)bodyWithEdgeLoopFromRect:(CGRect)rect;
/// Class method: body with texture size.
+ (SKPhysicsBody *)bodyWithTexture:(SKTexture*)texture size:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: body with texture alpha threshold size.
+ (SKPhysicsBody *)bodyWithTexture:(SKTexture*)texture alphaThreshold:(float)alphaThreshold size:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: body with bodies.
+ (SKPhysicsBody *)bodyWithBodies:(NSArray<SKPhysicsBody*> *)bodies;
/// Whether it is dynamic.
@property (nonatomic, getter = isDynamic) BOOL dynamic;
/// Whether uses precise collision detection.
@property (nonatomic) BOOL usesPreciseCollisionDetection;
/// Whether allows rotation.
@property (nonatomic) BOOL allowsRotation;
/// Whether pinned.
@property (nonatomic) BOOL pinned API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Whether it is resting.
@property (nonatomic, getter = isResting) BOOL resting;
/// The friction.
@property (nonatomic) CGFloat friction;
/// The charge.
@property (nonatomic) CGFloat charge API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The restitution.
@property (nonatomic) CGFloat restitution;
/// The linear damping.
@property (nonatomic, assign) CGFloat linearDamping;
/// The angular damping.
@property (nonatomic, assign) CGFloat angularDamping;
/// The density.
@property (nonatomic) CGFloat density;
/// The mass.
@property (nonatomic) CGFloat mass;
/// The area (read only).
@property (nonatomic, readonly) CGFloat area;
/// Whether affected by gravity.
@property (nonatomic, assign) BOOL affectedByGravity;
/// The field bit mask.
@property (nonatomic, assign) uint32_t fieldBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The category bit mask.
@property (nonatomic, assign) uint32_t categoryBitMask;
/// The collision bit mask.
@property (nonatomic, assign) uint32_t collisionBitMask;
/// The contact test bit mask.
@property (nonatomic, assign) uint32_t contactTestBitMask;
/// The joints (read only).
@property (nonatomic, readonly) NSArray<SKPhysicsJoint*> *joints;
/// The node (read only).
@property (nonatomic, readonly, weak, nullable) SKNode *node;
/// The velocity.
@property (nonatomic) CGVector velocity;
/// The angular velocity.
@property (nonatomic) CGFloat angularVelocity;
/// Instance method: apply force.
- (void)applyForce:(CGVector)force;
/// Instance method: apply force at point.
- (void)applyForce:(CGVector)force atPoint:(CGPoint)point;
/// Instance method: apply torque.
- (void)applyTorque:(CGFloat)torque;
/// Instance method: apply impulse.
- (void)applyImpulse:(CGVector)impulse;
/// Instance method: apply impulse at point.
- (void)applyImpulse:(CGVector)impulse atPoint:(CGPoint)point;
/// Instance method: apply angular impulse.
- (void)applyAngularImpulse:(CGFloat)impulse;
/// Instance method: all contacted bodies.
- (NSArray<SKPhysicsBody*> *)allContactedBodies;
@end
NS_ASSUME_NONNULL_END
