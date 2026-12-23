#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNPhysicsFieldScope : NSInteger;
typedef enum SCNPhysicsFieldScope SCNPhysicsFieldScope;

/// Where a field works.
enum API_AVAILABLE(macos(10.10)) SCNPhysicsFieldScope : NSInteger {
    /// Inside its extent.
    SCNPhysicsFieldScopeInsideExtent,
    /// Outside its extent.
    SCNPhysicsFieldScopeOutsideExtent
};
@class SCNPhysicsField;
/// Gives the force on a body from its place, speed, mass, charge and the time.
typedef SCNVector3 (^SCNFieldForceEvaluator)(SCNVector3, SCNVector3, float, float, NSTimeInterval);

/// A force on every body around a node.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsField : NSObject <NSCopying, NSSecureCoding>
/// How strong it is.
@property (nonatomic) CGFloat strength;
/// How fast it gets weaker with distance.
@property (nonatomic) CGFloat falloffExponent;
/// The distance within which it gets no stronger.
@property (nonatomic) CGFloat minimumDistance;
/// Whether it works.
@property (getter=isActive, nonatomic) BOOL active;
/// Whether other fields don't work where it does.
@property (getter=isExclusive, nonatomic) BOOL exclusive;
/// How far it goes each way from the middle.
@property (nonatomic) SCNVector3 halfExtent;
/// Whether its extent is a ball, and not a box.
@property (nonatomic) BOOL usesEllipsoidalExtent;
/// Whether it works inside or outside.
@property (nonatomic) SCNPhysicsFieldScope scope;
/// Where its middle is from the node.
@property (nonatomic) SCNVector3 offset;
/// Its axis.
@property (nonatomic) SCNVector3 direction;
/// Its kinds; a body answers those its own category has.
@property (nonatomic) NSUInteger categoryBitMask API_AVAILABLE(macos(10.10));
/// Makes one that slows bodies down.
+ (nonnull SCNPhysicsField *)dragField;
/// Makes one that takes bodies around its axis.
+ (nonnull SCNPhysicsField *)vortexField;
/// Makes one that pulls bodies to its middle.
+ (nonnull SCNPhysicsField *)radialGravityField;
/// Makes one that pulls bodies along its direction.
+ (nonnull SCNPhysicsField *)linearGravityField;
/// Makes one that pushes any way.
+ (nonnull SCNPhysicsField *)noiseFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
/// Makes one that pushes any way, harder the faster a body is.
+ (nonnull SCNPhysicsField *)turbulenceFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
/// Makes one that pulls to its middle, harder the farther away.
+ (nonnull SCNPhysicsField *)springField;
/// Makes one that pulls or pushes by charge.
+ (nonnull SCNPhysicsField *)electricField;
/// Makes one that pushes by charge and speed.
+ (nonnull SCNPhysicsField *)magneticField;
/// Makes one from a block.
+ (nonnull SCNPhysicsField *)customFieldWithEvaluationBlock:(nonnull SCNFieldForceEvaluator)block;
@end

#ifdef __cplusplus
}
#endif
