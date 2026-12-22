#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNPhysicsFieldScope : NSInteger;
typedef enum SCNPhysicsFieldScope SCNPhysicsFieldScope;

enum API_AVAILABLE(macos(10.10)) SCNPhysicsFieldScope : NSInteger {
    SCNPhysicsFieldScopeInsideExtent,
    SCNPhysicsFieldScopeOutsideExtent
};
@class SCNPhysicsField;
typedef SCNVector3 (^SCNFieldForceEvaluator)(SCNVector3, SCNVector3, float, float, NSTimeInterval);

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsField : NSObject <NSCopying, NSSecureCoding>
@property (nonatomic) CGFloat strength;
@property (nonatomic) CGFloat falloffExponent;
@property (nonatomic) CGFloat minimumDistance;
@property (getter=isActive, nonatomic) BOOL active;
@property (getter=isExclusive, nonatomic) BOOL exclusive;
@property (nonatomic) SCNVector3 halfExtent;
@property (nonatomic) BOOL usesEllipsoidalExtent;
@property (nonatomic) SCNPhysicsFieldScope scope;
@property (nonatomic) SCNVector3 offset;
@property (nonatomic) SCNVector3 direction;
@property (nonatomic) NSUInteger categoryBitMask API_AVAILABLE(macos(10.10));
+ (nonnull SCNPhysicsField *)dragField;
+ (nonnull SCNPhysicsField *)vortexField;
+ (nonnull SCNPhysicsField *)radialGravityField;
+ (nonnull SCNPhysicsField *)linearGravityField;
+ (nonnull SCNPhysicsField *)noiseFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
+ (nonnull SCNPhysicsField *)turbulenceFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
+ (nonnull SCNPhysicsField *)springField;
+ (nonnull SCNPhysicsField *)electricField;
+ (nonnull SCNPhysicsField *)magneticField;
+ (nonnull SCNPhysicsField *)customFieldWithEvaluationBlock:(nonnull SCNFieldForceEvaluator)block;
@end

#ifdef __cplusplus
}
#endif
