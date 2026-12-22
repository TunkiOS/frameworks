#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@protocol SCNBoundingVolume <NSObject>
- (BOOL)getBoundingBoxMin:(nullable SCNVector3 *)min max:(nullable SCNVector3 *)max __attribute__((swift_private));
- (void)setBoundingBoxMin:(nullable SCNVector3 *)min max:(nullable SCNVector3 *)max API_AVAILABLE(macos(10.9)) __attribute__((swift_private));
- (BOOL)getBoundingSphereCenter:(nullable SCNVector3 *)center radius:(nullable CGFloat *)radius __attribute__((swift_private));
@end
