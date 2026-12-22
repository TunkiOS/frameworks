#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNPhysicsBody;
@class SCNPhysicsShape;
@class SCNPhysicsWorld;
@class SCNPhysicsContact;
@class SCNPhysicsBehavior;
@class SCNHitTestResult;
typedef NSString *SCNPhysicsTestOption __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SCNPhysicsTestOption SCNPhysicsTestCollisionBitMaskKey API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNPhysicsTestOption SCNPhysicsTestSearchModeKey API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNPhysicsTestOption SCNPhysicsTestBackfaceCullingKey API_AVAILABLE(macos(10.10));
typedef NSString *SCNPhysicsTestSearchMode __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const SCNPhysicsTestSearchMode SCNPhysicsTestSearchModeAny API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNPhysicsTestSearchMode SCNPhysicsTestSearchModeClosest API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNPhysicsTestSearchMode SCNPhysicsTestSearchModeAll API_AVAILABLE(macos(10.10));

API_AVAILABLE(macos(10.10))
@protocol SCNPhysicsContactDelegate <NSObject>
@optional
- (void)physicsWorld:(nonnull SCNPhysicsWorld *)world didBeginContact:(nonnull SCNPhysicsContact *)contact;
- (void)physicsWorld:(nonnull SCNPhysicsWorld *)world didUpdateContact:(nonnull SCNPhysicsContact *)contact;
- (void)physicsWorld:(nonnull SCNPhysicsWorld *)world didEndContact:(nonnull SCNPhysicsContact *)contact;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsWorld : NSObject <NSSecureCoding>
@property (nonatomic) SCNVector3 gravity;
@property (nonatomic) CGFloat speed;
@property (nonatomic) NSTimeInterval timeStep;
@property (atomic, weak, nullable) id<SCNPhysicsContactDelegate> contactDelegate;
- (void)addBehavior:(nonnull SCNPhysicsBehavior *)behavior;
- (void)removeBehavior:(nonnull SCNPhysicsBehavior *)behavior;
- (void)removeAllBehaviors;
@property (readonly, nonatomic) NSArray<SCNPhysicsBehavior *> * _Nonnull allBehaviors;
- (nonnull NSArray<SCNHitTestResult *> *)rayTestWithSegmentFromPoint:(SCNVector3)origin toPoint:(SCNVector3)dest options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
- (nonnull NSArray<SCNPhysicsContact *> *)contactTestBetweenBody:(nonnull SCNPhysicsBody *)bodyA andBody:(nonnull SCNPhysicsBody *)bodyB options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
- (nonnull NSArray<SCNPhysicsContact *> *)contactTestWithBody:(nonnull SCNPhysicsBody *)body options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
- (nonnull NSArray<SCNPhysicsContact *> *)convexSweepTestWithShape:(nonnull SCNPhysicsShape *)shape fromTransform:(SCNMatrix4)from toTransform:(SCNMatrix4)to options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
- (void)updateCollisionPairs;
@end

// The names these had before.
#define SCNPhysicsTestOptionCollisionBitMask SCNPhysicsTestCollisionBitMaskKey
#define SCNPhysicsTestOptionSearchMode SCNPhysicsTestSearchModeKey
#define SCNPhysicsTestOptionBackfaceCulling SCNPhysicsTestBackfaceCullingKey

#ifdef __cplusplus
}
#endif
