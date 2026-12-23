#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <SceneKit/SCNAnimation.h>

@class SCNNode;

#ifdef __cplusplus
extern "C" {
#endif

/// Something that holds for a node after everything else has moved it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNConstraint : NSObject <NSCopying, NSSecureCoding, SCNAnimatable>
/// Whether it holds.
@property (getter=isEnabled, nonatomic) BOOL enabled API_AVAILABLE(macos(10.10));
/// How much of it is done, from 0 to 1.
@property (nonatomic) CGFloat influenceFactor API_AVAILABLE(macos(10.10));
/// Whether it starts from where it left the node in the frame before.
@property (getter=isIncremental, nonatomic) BOOL incremental API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

/// Turns a node to look at another.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNLookAtConstraint : SCNConstraint
/// Makes one that looks at a node.
+ (nonnull instancetype)lookAtConstraintWithTarget:(nullable SCNNode *)target;
/// The node to look at.
@property (retain, nonatomic, nullable) SCNNode *target;
/// A place in the target's space to look at, in place of its middle.
@property (assign, nonatomic) SCNVector3 targetOffset API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The way that counts as the node's front.
@property (assign, nonatomic) SCNVector3 localFront API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The way that is up.
@property (assign, nonatomic) SCNVector3 worldUp API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Whether the node keeps level.
@property (nonatomic) BOOL gimbalLockEnabled;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCNBillboardAxis : NSUInteger;
typedef enum SCNBillboardAxis SCNBillboardAxis;

/// The axes a node may turn about.
enum SCNBillboardAxis : NSUInteger {
    /// The x axis.
    SCNBillboardAxisX = 1 << 0,
    /// The y axis.
    SCNBillboardAxisY = 1 << 1,
    /// The z axis.
    SCNBillboardAxisZ = 1 << 2,
    /// All axes.
    SCNBillboardAxisAll = SCNBillboardAxisX | SCNBillboardAxisY | SCNBillboardAxisZ
};

/// Turns a node to face the camera.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface SCNBillboardConstraint : SCNConstraint
/// Makes one that turns about all axes.
+ (nonnull instancetype)billboardConstraint;
/// The axes it turns about.
@property (nonatomic) SCNBillboardAxis freeAxes;
@end

/// Gives a node what a block returns.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNTransformConstraint : SCNConstraint
/// Makes one for the whole transform, of the world or of the parent.
+ (nonnull instancetype)transformConstraintInWorldSpace:(BOOL)world withBlock:(nonnull SCNMatrix4 (^)(SCNNode * _Nonnull __strong, SCNMatrix4))block;
/// Makes one for the place.
+ (nonnull instancetype)positionConstraintInWorldSpace:(BOOL)world withBlock:(nonnull SCNVector3 (^)(SCNNode * _Nonnull __strong, SCNVector3))block API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Makes one for the turn.
+ (nonnull instancetype)orientationConstraintInWorldSpace:(BOOL)world withBlock:(nonnull SCNQuaternion (^)(SCNNode * _Nonnull __strong, SCNQuaternion))block API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
@end

/// Turns the joints above a node so that it reaches a place.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNIKConstraint : SCNConstraint
/// Makes one for the chain down from a node.
- (nonnull instancetype)initWithChainRootNode:(nonnull SCNNode *)chainRootNode API_AVAILABLE(macos(10.11), ios(9.0));
/// Makes one for the chain down from a node.
+ (nonnull instancetype)inverseKinematicsConstraintWithChainRootNode:(nonnull SCNNode *)chainRootNode;
/// The first node of the chain.
@property (readonly, nonatomic) SCNNode * _Nonnull chainRootNode;
/// The place to reach, in the world.
@property (nonatomic) SCNVector3 targetPosition;
/// Sets how far a joint may turn, in degrees.
- (void)setMaxAllowedRotationAngle:(CGFloat)angle forJoint:(nonnull SCNNode *)node;
/// How far a joint may turn, in degrees; 180 if never set.
- (CGFloat)maxAllowedRotationAngleForJoint:(nonnull SCNNode *)node;
@end

/// Keeps a node between two distances from another.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNDistanceConstraint : SCNConstraint
/// Makes one for a node.
+ (nonnull instancetype)distanceConstraintWithTarget:(nullable SCNNode *)target;
/// The node to keep a distance from.
@property (retain, nonatomic, nullable) SCNNode *target;
/// The nearest it may be.
@property (assign, nonatomic) CGFloat minimumDistance;
/// The farthest it may be.
@property (assign, nonatomic) CGFloat maximumDistance;
@end

/// Makes a node do what another does.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNReplicatorConstraint : SCNConstraint
/// Makes one that follows a node.
+ (nonnull instancetype)replicatorConstraintWithTarget:(nullable SCNNode *)target;
/// The node to follow.
@property (retain, nonatomic, nullable) SCNNode *target;
/// Whether it turns the same.
@property (assign, nonatomic) BOOL replicatesOrientation;
/// Whether it moves the same.
@property (assign, nonatomic) BOOL replicatesPosition;
/// Whether it is as big.
@property (assign, nonatomic) BOOL replicatesScale;
/// A turn to add.
@property (assign, nonatomic) SCNQuaternion orientationOffset;
/// A distance to add.
@property (assign, nonatomic) SCNVector3 positionOffset;
/// A scale to multiply by.
@property (assign, nonatomic) SCNVector3 scaleOffset;
@end

/// Keeps a node from moving too suddenly.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNAccelerationConstraint : SCNConstraint
/// Makes one.
+ (nonnull instancetype)accelerationConstraint;
/// The most its speed may change in a second.
@property (assign, nonatomic) CGFloat maximumLinearAcceleration;
/// The most speed it may have.
@property (assign, nonatomic) CGFloat maximumLinearVelocity;
/// How far from the end it starts to slow down.
@property (assign, nonatomic) CGFloat decelerationDistance;
/// How much of the speed is lost.
@property (assign, nonatomic) CGFloat damping;
@end

/// Keeps a node out of the bodies around it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNSliderConstraint : SCNConstraint
/// Makes one.
+ (nonnull instancetype)sliderConstraint;
/// The kinds of nodes it stays out of.
@property (assign, nonatomic) NSUInteger collisionCategoryBitMask;
/// How big the node counts as.
@property (assign, nonatomic) CGFloat radius;
/// Where its ball's middle is from the node.
@property (assign, nonatomic) SCNVector3 offset;
@end

@class SCNAvoidOccluderConstraint;

/// Decides what a node gets out of the way of.
API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0))
@protocol SCNAvoidOccluderConstraintDelegate <NSObject>
@optional
/// Whether to mind something in between.
- (BOOL)avoidOccluderConstraint:(nonnull SCNAvoidOccluderConstraint *)constraint shouldAvoidOccluder:(nonnull SCNNode *)occluder forNode:(nonnull SCNNode *)node;
/// The node has moved because of something.
- (void)avoidOccluderConstraint:(nonnull SCNAvoidOccluderConstraint *)constraint didAvoidOccluder:(nonnull SCNNode *)occluder forNode:(nonnull SCNNode *)node;
@end

/// Moves a node to where nothing is between it and another.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNAvoidOccluderConstraint : SCNConstraint
/// Makes one that keeps a node in sight.
+ (nonnull instancetype)avoidOccluderConstraintWithTarget:(nullable SCNNode *)target;
/// Decides what counts.
@property (assign, nonatomic) id<SCNAvoidOccluderConstraintDelegate> _Nonnull delegate;
/// The node to keep in sight.
@property (retain, nonatomic, nullable) SCNNode *target;
/// The kinds of nodes that count as in the way.
@property (assign, nonatomic) NSUInteger occluderCategoryBitMask;
/// How far in front of what is in the way to go.
@property (assign, nonatomic) CGFloat bias;
@end

#ifdef __cplusplus
}
#endif
