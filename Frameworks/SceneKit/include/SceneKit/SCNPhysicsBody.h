#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNPhysicsShape;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNPhysicsBodyType : NSInteger;
typedef enum SCNPhysicsBodyType SCNPhysicsBodyType;

/// What moves a body.
enum API_AVAILABLE(macos(10.10)) SCNPhysicsBodyType : NSInteger {
    /// Nothing.
    SCNPhysicsBodyTypeStatic,
    /// Forces and other bodies.
    SCNPhysicsBodyTypeDynamic,
    /// The program only; it pushes others.
    SCNPhysicsBodyTypeKinematic
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCNPhysicsCollisionCategory : NSUInteger;
typedef enum SCNPhysicsCollisionCategory SCNPhysicsCollisionCategory;

/// The kinds bodies have at first.
enum API_AVAILABLE(macos(10.10)) SCNPhysicsCollisionCategory : NSUInteger {
    /// Bodies that move.
    SCNPhysicsCollisionCategoryDefault = 1 << 0,
    /// Bodies that don't.
    SCNPhysicsCollisionCategoryStatic = 1 << 1,
    /// Every kind.
    SCNPhysicsCollisionCategoryAll = ~0UL
};

/// What a node is in the world of forces.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsBody : NSObject <NSCopying, NSSecureCoding>
/// Makes one that stays.
+ (nonnull instancetype)staticBody;
/// Makes one that forces move.
+ (nonnull instancetype)dynamicBody;
/// Makes one that only the program moves.
+ (nonnull instancetype)kinematicBody;
/// Makes one with a shape; without one it has the node's.
+ (nonnull instancetype)bodyWithType:(SCNPhysicsBodyType)type shape:(nullable SCNPhysicsShape *)shape;
/// What moves it.
@property (nonatomic) SCNPhysicsBodyType type;
/// How heavy it is, in kilograms.
@property (nonatomic) CGFloat mass;
/// How hard it is to turn about each axis. It is kept, and changes nothing here.
@property (nonatomic) SCNVector3 momentOfInertia API_AVAILABLE(ios(9.0), macos(10.11));
/// Whether that is worked out from the shape.
@property (nonatomic) BOOL usesDefaultMomentOfInertia API_AVAILABLE(ios(9.0), macos(10.11));
/// Its electric charge, in coulombs.
@property (nonatomic) CGFloat charge;
/// How much it rubs. For two bodies, theirs are multiplied.
@property (nonatomic) CGFloat friction;
/// How much of its speed is left when it bounces. For two bodies, theirs are multiplied.
@property (nonatomic) CGFloat restitution;
/// How much it rubs when it rolls.
@property (nonatomic) CGFloat rollingFriction;
/// The shape that hits others.
@property (retain, nonatomic, nullable) SCNPhysicsShape *physicsShape;
/// Whether it has come to rest.
@property (readonly, nonatomic) BOOL isResting;
/// Whether it may come to rest.
@property (nonatomic) BOOL allowsResting;
/// How fast it moves, in meters per second.
@property (nonatomic) SCNVector3 velocity;
/// How fast it turns: an axis, and radians per second.
@property (nonatomic) SCNVector4 angularVelocity;
/// How much of its speed is lost in a second.
@property (nonatomic) CGFloat damping;
/// How much of its turning is lost in a second.
@property (nonatomic) CGFloat angularDamping;
/// How much it can move along each axis.
@property (nonatomic) SCNVector3 velocityFactor;
/// How much it can turn about each axis.
@property (nonatomic) SCNVector3 angularVelocityFactor;
/// The kinds it counts as.
@property (nonatomic) NSUInteger categoryBitMask;
/// The kinds of bodies it bumps into.
@property (nonatomic) NSUInteger collisionBitMask;
/// The kinds of bodies whose touch the world's delegate is told of.
@property (nonatomic) NSUInteger contactTestBitMask API_AVAILABLE(ios(9.0), macos(10.11));
/// Whether gravity pulls it.
@property (getter=isAffectedByGravity, nonatomic) BOOL affectedByGravity API_AVAILABLE(ios(9.0), macos(10.11));
/// Pushes it in the middle, for a step or all at once.
- (void)applyForce:(SCNVector3)direction impulse:(BOOL)impulse;
/// Pushes it at a point, for a step or all at once.
- (void)applyForce:(SCNVector3)direction atPosition:(SCNVector3)position impulse:(BOOL)impulse;
/// Turns it about an axis, for a step or all at once.
- (void)applyTorque:(SCNVector4)torque impulse:(BOOL)impulse;
/// Takes back what was pushed in this step.
- (void)clearAllForces;
/// Moves the body to where its node is.
- (void)resetTransform;
/// Puts it to rest or wakes it.
- (void)setResting:(BOOL)resting API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0));
/// How far it moves in a step before what lies between is looked at; 0 for never.
@property (nonatomic) CGFloat continuousCollisionDetectionThreshold API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
/// Where its middle of mass is.
@property (nonatomic) SCNVector3 centerOfMassOffset API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
/// The speed below which it may come to rest.
@property (nonatomic) CGFloat linearRestingThreshold API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
/// The turning below which it may come to rest.
@property (nonatomic) CGFloat angularRestingThreshold API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@end

#ifdef __cplusplus
}
#endif
