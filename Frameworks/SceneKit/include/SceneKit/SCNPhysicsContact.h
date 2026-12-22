#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsContact : NSObject
@property (readonly, nonatomic) SCNNode * _Nonnull nodeA;
@property (readonly, nonatomic) SCNNode * _Nonnull nodeB;
@property (readonly, nonatomic) SCNVector3 contactPoint;
@property (readonly, nonatomic) SCNVector3 contactNormal;
@property (readonly, nonatomic) CGFloat collisionImpulse;
@property (readonly, nonatomic) CGFloat penetrationDistance;
@property (readonly, nonatomic) CGFloat sweepTestFraction API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
