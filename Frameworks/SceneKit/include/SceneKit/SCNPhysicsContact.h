#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;

#ifdef __cplusplus
extern "C" {
#endif

/// Where two bodies touch.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsContact : NSObject
/// The first body's node.
@property (readonly, nonatomic) SCNNode * _Nonnull nodeA;
/// The second body's node.
@property (readonly, nonatomic) SCNNode * _Nonnull nodeB;
/// Where, in the world.
@property (readonly, nonatomic) SCNVector3 contactPoint;
/// The way the surface faces there.
@property (readonly, nonatomic) SCNVector3 contactNormal;
/// How hard they hit, in newton seconds.
@property (readonly, nonatomic) CGFloat collisionImpulse;
/// How far they are in each other, in meters.
@property (readonly, nonatomic) CGFloat penetrationDistance;
/// How far a swept shape got, from 0 to 1.
@property (readonly, nonatomic) CGFloat sweepTestFraction API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
