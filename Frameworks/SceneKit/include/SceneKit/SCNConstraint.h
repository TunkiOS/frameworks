#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <SceneKit/SCNAnimation.h>

@class SCNNode;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNConstraint : NSObject <NSCopying, NSSecureCoding, SCNAnimatable>
@property (getter=isEnabled, nonatomic) BOOL enabled API_AVAILABLE(macos(10.10));
@property (nonatomic) CGFloat influenceFactor API_AVAILABLE(macos(10.10));
@property (getter=isIncremental, nonatomic) BOOL incremental API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNLookAtConstraint : SCNConstraint
+ (nonnull instancetype)lookAtConstraintWithTarget:(nullable SCNNode *)target;
@property (retain, nonatomic, nullable) SCNNode *target;
@property (assign, nonatomic) SCNVector3 targetOffset API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (assign, nonatomic) SCNVector3 localFront API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (assign, nonatomic) SCNVector3 worldUp API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) BOOL gimbalLockEnabled;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCNBillboardAxis : NSUInteger;
typedef enum SCNBillboardAxis SCNBillboardAxis;

enum SCNBillboardAxis : NSUInteger {
    SCNBillboardAxisX = 1 << 0,
    SCNBillboardAxisY = 1 << 1,
    SCNBillboardAxisZ = 1 << 2,
    SCNBillboardAxisAll = SCNBillboardAxisX | SCNBillboardAxisY | SCNBillboardAxisZ
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface SCNBillboardConstraint : SCNConstraint
+ (nonnull instancetype)billboardConstraint;
@property (nonatomic) SCNBillboardAxis freeAxes;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNTransformConstraint : SCNConstraint
+ (nonnull instancetype)transformConstraintInWorldSpace:(BOOL)world withBlock:(nonnull SCNMatrix4 (^)(SCNNode * _Nonnull __strong, SCNMatrix4))block;
+ (nonnull instancetype)positionConstraintInWorldSpace:(BOOL)world withBlock:(nonnull SCNVector3 (^)(SCNNode * _Nonnull __strong, SCNVector3))block API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
+ (nonnull instancetype)orientationConstraintInWorldSpace:(BOOL)world withBlock:(nonnull SCNQuaternion (^)(SCNNode * _Nonnull __strong, SCNQuaternion))block API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNIKConstraint : SCNConstraint
- (nonnull instancetype)initWithChainRootNode:(nonnull SCNNode *)chainRootNode API_AVAILABLE(macos(10.11), ios(9.0));
+ (nonnull instancetype)inverseKinematicsConstraintWithChainRootNode:(nonnull SCNNode *)chainRootNode;
@property (readonly, nonatomic) SCNNode * _Nonnull chainRootNode;
@property (nonatomic) SCNVector3 targetPosition;
- (void)setMaxAllowedRotationAngle:(CGFloat)angle forJoint:(nonnull SCNNode *)node;
- (CGFloat)maxAllowedRotationAngleForJoint:(nonnull SCNNode *)node;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNDistanceConstraint : SCNConstraint
+ (nonnull instancetype)distanceConstraintWithTarget:(nullable SCNNode *)target;
@property (retain, nonatomic, nullable) SCNNode *target;
@property (assign, nonatomic) CGFloat minimumDistance;
@property (assign, nonatomic) CGFloat maximumDistance;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNReplicatorConstraint : SCNConstraint
+ (nonnull instancetype)replicatorConstraintWithTarget:(nullable SCNNode *)target;
@property (retain, nonatomic, nullable) SCNNode *target;
@property (assign, nonatomic) BOOL replicatesOrientation;
@property (assign, nonatomic) BOOL replicatesPosition;
@property (assign, nonatomic) BOOL replicatesScale;
@property (assign, nonatomic) SCNQuaternion orientationOffset;
@property (assign, nonatomic) SCNVector3 positionOffset;
@property (assign, nonatomic) SCNVector3 scaleOffset;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNAccelerationConstraint : SCNConstraint
+ (nonnull instancetype)accelerationConstraint;
@property (assign, nonatomic) CGFloat maximumLinearAcceleration;
@property (assign, nonatomic) CGFloat maximumLinearVelocity;
@property (assign, nonatomic) CGFloat decelerationDistance;
@property (assign, nonatomic) CGFloat damping;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNSliderConstraint : SCNConstraint
+ (nonnull instancetype)sliderConstraint;
@property (assign, nonatomic) NSUInteger collisionCategoryBitMask;
@property (assign, nonatomic) CGFloat radius;
@property (assign, nonatomic) SCNVector3 offset;
@end

@class SCNAvoidOccluderConstraint;

API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0))
@protocol SCNAvoidOccluderConstraintDelegate <NSObject>
@optional
- (BOOL)avoidOccluderConstraint:(nonnull SCNAvoidOccluderConstraint *)constraint shouldAvoidOccluder:(nonnull SCNNode *)occluder forNode:(nonnull SCNNode *)node;
- (void)avoidOccluderConstraint:(nonnull SCNAvoidOccluderConstraint *)constraint didAvoidOccluder:(nonnull SCNNode *)occluder forNode:(nonnull SCNNode *)node;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNAvoidOccluderConstraint : SCNConstraint
+ (nonnull instancetype)avoidOccluderConstraintWithTarget:(nullable SCNNode *)target;
@property (assign, nonatomic) id<SCNAvoidOccluderConstraintDelegate> _Nonnull delegate;
@property (retain, nonatomic, nullable) SCNNode *target;
@property (assign, nonatomic) NSUInteger occluderCategoryBitMask;
@property (assign, nonatomic) CGFloat bias;
@end

#ifdef __cplusplus
}
#endif
