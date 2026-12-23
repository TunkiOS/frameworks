#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;
@class SCNPhysicsBody;

#ifdef __cplusplus
extern "C" {
#endif

/// What holds bodies together or drives them.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsBehavior : NSObject <NSSecureCoding>
@end

/// Lets two bodies turn about one axis.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsHingeJoint : SCNPhysicsBehavior
/// Joins two bodies.
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA axisA:(SCNVector3)axisA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB axisB:(SCNVector3)axisB anchorB:(SCNVector3)anchorB;
/// Joins a body to the world.
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body axis:(SCNVector3)axis anchor:(SCNVector3)anchor;
/// The first body.
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull bodyA;
/// The joint's axis, as the first body sees it.
@property (nonatomic) SCNVector3 axisA;
/// Where the joint is, as the first body sees it.
@property (nonatomic) SCNVector3 anchorA;
/// The second body; none when the first is held to the world.
@property (readonly, nonatomic, nullable) SCNPhysicsBody *bodyB;
/// The joint's axis, as the second body sees it.
@property (nonatomic) SCNVector3 axisB;
/// Where the joint is, as the second body sees it.
@property (nonatomic) SCNVector3 anchorB;
@end

/// Holds a point of two bodies together, turning any way.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsBallSocketJoint : SCNPhysicsBehavior
/// Joins two bodies.
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB anchorB:(SCNVector3)anchorB;
/// Joins a body to the world.
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body anchor:(SCNVector3)anchor;
/// The first body.
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull bodyA;
/// Where the joint is, as the first body sees it.
@property (nonatomic) SCNVector3 anchorA;
/// The second body; none when the first is held to the world.
@property (readonly, nonatomic, nullable) SCNPhysicsBody *bodyB;
/// Where the joint is, as the second body sees it.
@property (nonatomic) SCNVector3 anchorB;
@end

/// Lets two bodies slide along an axis and turn about it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsSliderJoint : SCNPhysicsBehavior
/// Joins two bodies.
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA axisA:(SCNVector3)axisA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB axisB:(SCNVector3)axisB anchorB:(SCNVector3)anchorB;
/// Joins a body to the world.
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body axis:(SCNVector3)axis anchor:(SCNVector3)anchor;
/// The first body.
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull bodyA;
/// The joint's axis, as the first body sees it.
@property (nonatomic) SCNVector3 axisA;
/// Where the joint is, as the first body sees it.
@property (nonatomic) SCNVector3 anchorA;
/// The second body; none when the first is held to the world.
@property (readonly, nonatomic, nullable) SCNPhysicsBody *bodyB;
/// The joint's axis, as the second body sees it.
@property (nonatomic) SCNVector3 axisB;
/// Where the joint is, as the second body sees it.
@property (nonatomic) SCNVector3 anchorB;
/// The least it slides.
@property (nonatomic) CGFloat minimumLinearLimit;
/// The most it slides.
@property (nonatomic) CGFloat maximumLinearLimit;
/// The least it turns.
@property (nonatomic) CGFloat minimumAngularLimit;
/// The most it turns.
@property (nonatomic) CGFloat maximumAngularLimit;
/// The speed its motor slides it to.
@property (nonatomic) CGFloat motorTargetLinearVelocity;
/// The most force that motor has.
@property (nonatomic) CGFloat motorMaximumForce;
/// The speed its motor turns it to.
@property (nonatomic) CGFloat motorTargetAngularVelocity;
/// The most torque that motor has.
@property (nonatomic) CGFloat motorMaximumTorque;
@end

/// Holds two bodies at a point, swinging and twisting so far. The limits are kept, and don't hold here.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNPhysicsConeTwistJoint : SCNPhysicsBehavior
/// Joins two bodies.
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA frameA:(SCNMatrix4)frameA bodyB:(nonnull SCNPhysicsBody *)bodyB frameB:(SCNMatrix4)frameB;
/// Joins a body to the world.
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body frame:(SCNMatrix4)frame;
/// The first body.
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull bodyA;
/// The joint's place and turn, as the first body sees it.
@property (nonatomic) SCNMatrix4 frameA;
/// The second body; none when the first is held to the world.
@property (readonly, nonatomic, nullable) SCNPhysicsBody *bodyB;
/// The joint's place and turn, as the second body sees it.
@property (nonatomic) SCNMatrix4 frameB;
/// How far it swings about the first axis across.
@property (nonatomic) CGFloat maximumAngularLimit1;
/// How far it swings about the second axis across.
@property (nonatomic) CGFloat maximumAngularLimit2;
/// How far it twists.
@property (nonatomic) CGFloat maximumTwistAngle;
@end

/// A wheel of a vehicle.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsVehicleWheel : NSObject <NSCopying, NSSecureCoding>
/// Makes one shown by a node.
+ (nonnull instancetype)wheelWithNode:(nonnull SCNNode *)node;
/// The node that shows it.
@property (readonly) SCNNode * _Nonnull node;
/// How stiff its spring is.
@property CGFloat suspensionStiffness;
/// How much the spring's going in is damped.
@property CGFloat suspensionCompression;
/// How much the spring's going out is damped.
@property CGFloat suspensionDamping;
/// How far the spring goes either way, in centimeters.
@property CGFloat maximumSuspensionTravel;
/// How well it grips.
@property CGFloat frictionSlip;
/// The most force the spring has.
@property CGFloat maximumSuspensionForce;
/// Where it is joined to the chassis.
@property SCNVector3 connectionPosition;
/// The way down from there, which it steers about.
@property SCNVector3 steeringAxis;
/// What it turns about.
@property SCNVector3 axle;
/// The distance from the middle to the surface.
@property CGFloat radius;
/// How long the spring is at rest, in meters.
@property CGFloat suspensionRestLength;
@end

/// A body on wheels with springs.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsVehicle : SCNPhysicsBehavior
/// Makes one.
+ (nonnull instancetype)vehicleWithChassisBody:(nonnull SCNPhysicsBody *)chassisBody wheels:(nonnull NSArray<SCNPhysicsVehicleWheel *> *)wheels;
/// How fast it goes forward.
@property (readonly, nonatomic) CGFloat speedInKilometersPerHour;
/// Its wheels.
@property (readonly, nonatomic) NSArray<SCNPhysicsVehicleWheel *> * _Nonnull wheels;
/// The body on them.
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull chassisBody;
/// Drives a wheel with a force until told otherwise.
- (void)applyEngineForce:(CGFloat)value forWheelAtIndex:(NSInteger)index;
/// Steers a wheel, in radians.
- (void)setSteeringAngle:(CGFloat)value forWheelAtIndex:(NSInteger)index;
/// Brakes a wheel with a force until told otherwise.
- (void)applyBrakingForce:(CGFloat)value forWheelAtIndex:(NSInteger)index;
@end

#ifdef __cplusplus
}
#endif
