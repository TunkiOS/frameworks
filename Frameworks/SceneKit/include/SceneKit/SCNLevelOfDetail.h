#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SceneKit/SCNGeometry.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A shape to show in place of a more detailed one.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNLevelOfDetail : NSObject <NSCopying, NSSecureCoding>
/// Makes one for when the shape is smaller than so many pixels.
+ (nonnull instancetype)levelOfDetailWithGeometry:(nullable SCNGeometry *)geometry screenSpaceRadius:(CGFloat)radius;
/// Makes one for when the shape is farther than a distance.
+ (nonnull instancetype)levelOfDetailWithGeometry:(nullable SCNGeometry *)geometry worldSpaceDistance:(CGFloat)distance;
/// What to show; none for nothing.
@property (readonly, nullable) SCNGeometry *geometry;
/// The size below which it is shown.
@property (readonly) CGFloat screenSpaceRadius;
/// The distance beyond which it is shown.
@property (readonly) CGFloat worldSpaceDistance;
@end

#ifdef __cplusplus
}
#endif
