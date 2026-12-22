#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNPhysicsBody;
@class SCNPhysicsShape;
@class SCNPhysicsWorld;
@class SCNPhysicsContact;
@class SCNPhysicsBehavior;
@class SCNHitTestResult;
/// How to look for bodies.
typedef NSString *SCNPhysicsTestOption __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// The kinds of bodies that count.
__attribute__((visibility("default"))) extern const SCNPhysicsTestOption SCNPhysicsTestCollisionBitMaskKey API_AVAILABLE(macos(10.10));
/// Which to give.
__attribute__((visibility("default"))) extern const SCNPhysicsTestOption SCNPhysicsTestSearchModeKey API_AVAILABLE(macos(10.10));
/// Whether faces seen from behind are left out.
__attribute__((visibility("default"))) extern const SCNPhysicsTestOption SCNPhysicsTestBackfaceCullingKey API_AVAILABLE(macos(10.10));
/// Which of the bodies found to give.
typedef NSString *SCNPhysicsTestSearchMode __attribute__((swift_wrapper(enum)));
/// The first found.
__attribute__((visibility("default"))) extern const SCNPhysicsTestSearchMode SCNPhysicsTestSearchModeAny API_AVAILABLE(macos(10.10));
/// The closest.
__attribute__((visibility("default"))) extern const SCNPhysicsTestSearchMode SCNPhysicsTestSearchModeClosest API_AVAILABLE(macos(10.10));
/// Every one.
__attribute__((visibility("default"))) extern const SCNPhysicsTestSearchMode SCNPhysicsTestSearchModeAll API_AVAILABLE(macos(10.10));

/// Told when bodies touch.
API_AVAILABLE(macos(10.10))
@protocol SCNPhysicsContactDelegate <NSObject>
@optional
/// Two bodies have started to touch.
- (void)physicsWorld:(nonnull SCNPhysicsWorld *)world didBeginContact:(nonnull SCNPhysicsContact *)contact;
/// Two bodies still touch, elsewhere or harder.
- (void)physicsWorld:(nonnull SCNPhysicsWorld *)world didUpdateContact:(nonnull SCNPhysicsContact *)contact;
/// Two bodies have come apart.
- (void)physicsWorld:(nonnull SCNPhysicsWorld *)world didEndContact:(nonnull SCNPhysicsContact *)contact;
@end

/// The forces of a scene.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsWorld : NSObject <NSSecureCoding>
/// What pulls bodies, in meters per second each second.
@property (nonatomic) SCNVector3 gravity;
/// How fast time goes for it; 1 is as usual.
@property (nonatomic) CGFloat speed;
/// How long a step is, in seconds.
@property (nonatomic) NSTimeInterval timeStep;
/// Told when bodies touch.
@property (atomic, weak, nullable) id<SCNPhysicsContactDelegate> contactDelegate;
/// Adds a joint or vehicle.
- (void)addBehavior:(nonnull SCNPhysicsBehavior *)behavior;
/// Takes a joint or vehicle away.
- (void)removeBehavior:(nonnull SCNPhysicsBehavior *)behavior;
/// Takes all joints and vehicles away.
- (void)removeAllBehaviors;
/// The joints and vehicles.
@property (readonly, nonatomic) NSArray<SCNPhysicsBehavior *> * _Nonnull allBehaviors;
/// Where a line in the world goes through bodies.
- (nonnull NSArray<SCNHitTestResult *> *)rayTestWithSegmentFromPoint:(SCNVector3)origin toPoint:(SCNVector3)dest options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
/// Where two bodies touch.
- (nonnull NSArray<SCNPhysicsContact *> *)contactTestBetweenBody:(nonnull SCNPhysicsBody *)bodyA andBody:(nonnull SCNPhysicsBody *)bodyB options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
/// Where a body touches any other.
- (nonnull NSArray<SCNPhysicsContact *> *)contactTestWithBody:(nonnull SCNPhysicsBody *)body options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
/// What a shape would hit on its way.
- (nonnull NSArray<SCNPhysicsContact *> *)convexSweepTestWithShape:(nonnull SCNPhysicsShape *)shape fromTransform:(SCNMatrix4)from toTransform:(SCNMatrix4)to options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
/// Looks for touching bodies now, and not at the next step.
- (void)updateCollisionPairs;
@end

// The names these had before.
#define SCNPhysicsTestOptionCollisionBitMask SCNPhysicsTestCollisionBitMaskKey
#define SCNPhysicsTestOptionSearchMode SCNPhysicsTestSearchModeKey
#define SCNPhysicsTestOptionBackfaceCulling SCNPhysicsTestBackfaceCullingKey

#ifdef __cplusplus
}
#endif
