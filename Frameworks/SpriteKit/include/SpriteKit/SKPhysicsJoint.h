#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKPhysicsBody.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// Base class for connections that constrain how two physics bodies move relative to each other.
SK_EXPORT @interface SKPhysicsJoint : NSObject <NSSecureCoding>
/// The first body attached by the joint.
@property (nonatomic, retain) SKPhysicsBody *bodyA;
/// The second body attached by the joint.
@property (nonatomic, retain) SKPhysicsBody *bodyB;
/// The force the joint is currently applying to hold its bodies together.
@property (nonatomic, readonly) CGVector reactionForce;
/// The torque the joint is currently applying to hold its bodies together.
@property (nonatomic, readonly) CGFloat reactionTorque;
@end
/// A joint that pins two bodies at a single point so they can rotate about it.
SK_EXPORT @interface SKPhysicsJointPin : SKPhysicsJoint
/// Creates a pin joint between two bodies at an anchor point in scene coordinates.
+ (SKPhysicsJointPin *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchor:(CGPoint)anchor;
/// Whether the joint restricts movement to the limits set on it.
@property (nonatomic) BOOL shouldEnableLimits;
/// The smallest relative rotation, in radians, the joint allows.
@property (nonatomic) CGFloat lowerAngleLimit;
/// The largest relative rotation, in radians, the joint allows.
@property (nonatomic) CGFloat upperAngleLimit;
/// Resistance to rotation about the pin.
@property (nonatomic) CGFloat frictionTorque;
/// Rotation speed the joint drives its bodies toward, in radians per second.
@property (nonatomic) CGFloat rotationSpeed;
@end
/// A joint that connects two bodies with a spring.
SK_EXPORT @interface SKPhysicsJointSpring : SKPhysicsJoint
/// Creates a spring joint between anchor points on two bodies, given in scene coordinates.
+ (SKPhysicsJointSpring *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchorA:(CGPoint)anchorA anchorB:(CGPoint)anchorB;
/// How quickly the spring's oscillation dies out.
@property (nonatomic) CGFloat damping;
/// The oscillation frequency of the spring, in hertz.
@property (nonatomic) CGFloat frequency;
@end
/// A joint that welds two bodies together so they move as one.
SK_EXPORT @interface SKPhysicsJointFixed : SKPhysicsJoint
/// Creates a fixed joint between two bodies at an anchor point in scene coordinates.
+ (SKPhysicsJointFixed *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchor:(CGPoint)anchor;
@end
/// A joint that lets one body slide along an axis relative to another.
SK_EXPORT @interface SKPhysicsJointSliding : SKPhysicsJoint
/// Creates a sliding joint between two bodies at an anchor point, allowing movement along the given axis.
+ (SKPhysicsJointSliding *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchor:(CGPoint)anchor axis:(CGVector)axis;
/// Whether the joint restricts movement to the limits set on it.
@property (nonatomic) BOOL shouldEnableLimits;
/// The smallest distance along the axis the joint allows.
@property (nonatomic) CGFloat lowerDistanceLimit;
/// The largest distance along the axis the joint allows.
@property (nonatomic) CGFloat upperDistanceLimit;
@end
/// A joint that keeps two bodies within a maximum distance of each other, like a rope.
SK_EXPORT @interface SKPhysicsJointLimit : SKPhysicsJoint
/// The greatest distance allowed between the two anchor points.
@property (nonatomic) CGFloat maxLength;
/// Creates a limit joint between anchor points on two bodies, given in scene coordinates.
+ (SKPhysicsJointLimit *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchorA:(CGPoint)anchorA anchorB:(CGPoint)anchorB;
@end
NS_ASSUME_NONNULL_END
