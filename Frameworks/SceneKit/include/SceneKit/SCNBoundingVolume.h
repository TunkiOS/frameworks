#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

/// What has a size.
@protocol SCNBoundingVolume <NSObject>
/// The corners of the smallest box around it, in its own space. False if it is empty.
- (BOOL)getBoundingBoxMin:(nullable SCNVector3 *)min max:(nullable SCNVector3 *)max __attribute__((swift_private));
/// Sets the box's corners, in place of those measured; null goes back.
- (void)setBoundingBoxMin:(nullable SCNVector3 *)min max:(nullable SCNVector3 *)max API_AVAILABLE(macos(10.9)) __attribute__((swift_private));
/// A ball around it, in its own space. False if it is empty.
- (BOOL)getBoundingSphereCenter:(nullable SCNVector3 *)center radius:(nullable CGFloat *)radius __attribute__((swift_private));
@end
