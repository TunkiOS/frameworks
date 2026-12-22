#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;
@class SCNPhysicsBody;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsBehavior : NSObject <NSSecureCoding>
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsHingeJoint : SCNPhysicsBehavior
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA axisA:(SCNVector3)axisA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB axisB:(SCNVector3)axisB anchorB:(SCNVector3)anchorB;
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body axis:(SCNVector3)axis anchor:(SCNVector3)anchor;
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull bodyA;
@property (nonatomic) SCNVector3 axisA;
@property (nonatomic) SCNVector3 anchorA;
@property (readonly, nonatomic, nullable) SCNPhysicsBody *bodyB;
@property (nonatomic) SCNVector3 axisB;
@property (nonatomic) SCNVector3 anchorB;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsBallSocketJoint : SCNPhysicsBehavior
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB anchorB:(SCNVector3)anchorB;
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body anchor:(SCNVector3)anchor;
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull bodyA;
@property (nonatomic) SCNVector3 anchorA;
@property (readonly, nonatomic, nullable) SCNPhysicsBody *bodyB;
@property (nonatomic) SCNVector3 anchorB;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsSliderJoint : SCNPhysicsBehavior
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA axisA:(SCNVector3)axisA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB axisB:(SCNVector3)axisB anchorB:(SCNVector3)anchorB;
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body axis:(SCNVector3)axis anchor:(SCNVector3)anchor;
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull bodyA;
@property (nonatomic) SCNVector3 axisA;
@property (nonatomic) SCNVector3 anchorA;
@property (readonly, nonatomic, nullable) SCNPhysicsBody *bodyB;
@property (nonatomic) SCNVector3 axisB;
@property (nonatomic) SCNVector3 anchorB;
@property (nonatomic) CGFloat minimumLinearLimit;
@property (nonatomic) CGFloat maximumLinearLimit;
@property (nonatomic) CGFloat minimumAngularLimit;
@property (nonatomic) CGFloat maximumAngularLimit;
@property (nonatomic) CGFloat motorTargetLinearVelocity;
@property (nonatomic) CGFloat motorMaximumForce;
@property (nonatomic) CGFloat motorTargetAngularVelocity;
@property (nonatomic) CGFloat motorMaximumTorque;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNPhysicsConeTwistJoint : SCNPhysicsBehavior
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA frameA:(SCNMatrix4)frameA bodyB:(nonnull SCNPhysicsBody *)bodyB frameB:(SCNMatrix4)frameB;
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body frame:(SCNMatrix4)frame;
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull bodyA;
@property (nonatomic) SCNMatrix4 frameA;
@property (readonly, nonatomic, nullable) SCNPhysicsBody *bodyB;
@property (nonatomic) SCNMatrix4 frameB;
@property (nonatomic) CGFloat maximumAngularLimit1;
@property (nonatomic) CGFloat maximumAngularLimit2;
@property (nonatomic) CGFloat maximumTwistAngle;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsVehicleWheel : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)wheelWithNode:(nonnull SCNNode *)node;
@property (readonly) SCNNode * _Nonnull node;
@property CGFloat suspensionStiffness;
@property CGFloat suspensionCompression;
@property CGFloat suspensionDamping;
@property CGFloat maximumSuspensionTravel;
@property CGFloat frictionSlip;
@property CGFloat maximumSuspensionForce;
@property SCNVector3 connectionPosition;
@property SCNVector3 steeringAxis;
@property SCNVector3 axle;
@property CGFloat radius;
@property CGFloat suspensionRestLength;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsVehicle : SCNPhysicsBehavior
+ (nonnull instancetype)vehicleWithChassisBody:(nonnull SCNPhysicsBody *)chassisBody wheels:(nonnull NSArray<SCNPhysicsVehicleWheel *> *)wheels;
@property (readonly, nonatomic) CGFloat speedInKilometersPerHour;
@property (readonly, nonatomic) NSArray<SCNPhysicsVehicleWheel *> * _Nonnull wheels;
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull chassisBody;
- (void)applyEngineForce:(CGFloat)value forWheelAtIndex:(NSInteger)index;
- (void)setSteeringAngle:(CGFloat)value forWheelAtIndex:(NSInteger)index;
- (void)applyBrakingForce:(CGFloat)value forWheelAtIndex:(NSInteger)index;
@end

#ifdef __cplusplus
}
#endif
