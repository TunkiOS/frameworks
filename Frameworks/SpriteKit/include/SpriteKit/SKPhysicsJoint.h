#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKPhysicsBody.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// The physics joint class.
SK_EXPORT @interface SKPhysicsJoint : NSObject <NSSecureCoding>
/// The body a.
@property (nonatomic, retain) SKPhysicsBody *bodyA;
/// The body b.
@property (nonatomic, retain) SKPhysicsBody *bodyB;
/// The reaction force (read only).
@property (nonatomic, readonly) CGVector reactionForce;
/// The reaction torque (read only).
@property (nonatomic, readonly) CGFloat reactionTorque;
@end
/// The physics joint pin class.
SK_EXPORT @interface SKPhysicsJointPin : SKPhysicsJoint
/// Class method: joint with body a body b anchor.
+ (SKPhysicsJointPin *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchor:(CGPoint)anchor;
/// Whether should enable limits.
@property (nonatomic) BOOL shouldEnableLimits;
/// The lower angle limit.
@property (nonatomic) CGFloat lowerAngleLimit;
/// The upper angle limit.
@property (nonatomic) CGFloat upperAngleLimit;
/// The friction torque.
@property (nonatomic) CGFloat frictionTorque;
/// The rotation speed.
@property (nonatomic) CGFloat rotationSpeed;
@end
/// The physics joint spring class.
SK_EXPORT @interface SKPhysicsJointSpring : SKPhysicsJoint
/// Class method: joint with body a body b anchor a anchor b.
+ (SKPhysicsJointSpring *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchorA:(CGPoint)anchorA anchorB:(CGPoint)anchorB;
/// The damping.
@property (nonatomic) CGFloat damping;
/// The frequency.
@property (nonatomic) CGFloat frequency;
@end
/// The physics joint fixed class.
SK_EXPORT @interface SKPhysicsJointFixed : SKPhysicsJoint
/// Class method: joint with body a body b anchor.
+ (SKPhysicsJointFixed *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchor:(CGPoint)anchor;
@end
/// The physics joint sliding class.
SK_EXPORT @interface SKPhysicsJointSliding : SKPhysicsJoint
/// Class method: joint with body a body b anchor axis.
+ (SKPhysicsJointSliding *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchor:(CGPoint)anchor axis:(CGVector)axis;
/// Whether should enable limits.
@property (nonatomic) BOOL shouldEnableLimits;
/// The lower distance limit.
@property (nonatomic) CGFloat lowerDistanceLimit;
/// The upper distance limit.
@property (nonatomic) CGFloat upperDistanceLimit;
@end
/// The physics joint limit class.
SK_EXPORT @interface SKPhysicsJointLimit : SKPhysicsJoint
/// The max length.
@property (nonatomic) CGFloat maxLength;
/// Class method: joint with body a body b anchor a anchor b.
+ (SKPhysicsJointLimit *)jointWithBodyA:(SKPhysicsBody *)bodyA bodyB:(SKPhysicsBody *)bodyB anchorA:(CGPoint)anchorA anchorB:(CGPoint)anchorB;
@end
NS_ASSUME_NONNULL_END
