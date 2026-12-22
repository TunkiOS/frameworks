#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKPhysicsBody.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// A link between two physics bodies that limits how they move relative to each other. Use one of the subclasses, and add the joint to the scene's physics world to make it act.
/// See https://developer.apple.com/documentation/spritekit/skphysicsjoint
SK_EXPORT @interface SKPhysicsJoint : NSObject <NSSecureCoding>
/// The first of the two linked bodies.
@property (nonatomic, retain) SKPhysicsBody *bodyA;
/// The second of the two linked bodies.
@property (nonatomic, retain) SKPhysicsBody *bodyB;
/// How hard the joint pulled to hold its bodies in the last simulation step: the force, in newtons, times the step's 1/120 of a second, as the system reports it.
@property (nonatomic, readonly) CGVector reactionForce;
/// The turning counterpart of `reactionForce`: the torque about the anchor, in newton-meters, times the step's 1/120 of a second.
@property (nonatomic, readonly) CGFloat reactionTorque;
@end
/// A joint that fastens two bodies at one point, like an axle, so each can still turn about it.
SK_EXPORT @interface SKPhysicsJointPin : SKPhysicsJoint
/// Pins the bodies together at the anchor, in scene coordinates.
+ (SKPhysicsJointPin *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchor:(CGPoint)anchor;
/// Whether the angle limits apply; NO by default.
@property (nonatomic) BOOL shouldEnableLimits;
/// How far the bodies may turn one way relative to each other, in radians, when limits are on.
@property (nonatomic) CGFloat lowerAngleLimit;
/// How far the bodies may turn the other way, in radians, when limits are on.
@property (nonatomic) CGFloat upperAngleLimit;
/// The torque that resists turning about the pin, like friction in the axle; 0 by default.
@property (nonatomic) CGFloat frictionTorque;
/// A speed, in radians per second, at which the joint turns the bodies about the pin, like a motor; 0 by default.
@property (nonatomic) CGFloat rotationSpeed;
@end
/// A joint that links two bodies with a spring between a point on each, so they bounce toward the distance they started at.
SK_EXPORT @interface SKPhysicsJointSpring : SKPhysicsJoint
/// Links the bodies with a spring between two anchors, in scene coordinates; the spring's rest length is the anchors' distance.
+ (SKPhysicsJointSpring *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchorA:(CGPoint)anchorA anchorB:(CGPoint)anchorB;
/// How quickly the spring's bouncing dies away, as a damping ratio: 0 bounces freely, 1 settles without overshooting.
@property (nonatomic) CGFloat damping;
/// How stiff the spring is, as the number of times a second it bounces; higher is stiffer.
@property (nonatomic) CGFloat frequency;
@end
/// A joint that holds two bodies rigidly together at a point, so they move and turn as one.
SK_EXPORT @interface SKPhysicsJointFixed : SKPhysicsJoint
/// Fastens the bodies together at the anchor, in scene coordinates.
+ (SKPhysicsJointFixed *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchor:(CGPoint)anchor;
@end
/// A joint that lets two bodies slide along a line relative to each other without turning, like a piston.
SK_EXPORT @interface SKPhysicsJointSliding : SKPhysicsJoint
/// Links the bodies at the anchor, in scene coordinates, so they may slide only along the axis.
+ (SKPhysicsJointSliding *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchor:(CGPoint)anchor axis:(CGVector)axis;
/// Whether the distance limits apply; NO by default.
@property (nonatomic) BOOL shouldEnableLimits;
/// How far, in points, the second body may slide back along the axis from where it started, when limits are on.
@property (nonatomic) CGFloat lowerDistanceLimit;
/// How far, in points, the second body may slide forward along the axis from where it started, when limits are on.
@property (nonatomic) CGFloat upperDistanceLimit;
@end
/// A joint that ties two bodies together like a rope: points on them may come closer, but no farther apart than a length.
SK_EXPORT @interface SKPhysicsJointLimit : SKPhysicsJoint
/// The longest the rope may stretch; it starts as the anchors' distance.
@property (nonatomic) CGFloat maxLength;
/// Ties a rope between two anchors, in scene coordinates.
+ (SKPhysicsJointLimit *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchorA:(CGPoint)anchorA anchorB:(CGPoint)anchorB;
@end
NS_ASSUME_NONNULL_END
