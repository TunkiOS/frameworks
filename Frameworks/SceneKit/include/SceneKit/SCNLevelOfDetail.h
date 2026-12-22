#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SceneKit/SCNGeometry.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNLevelOfDetail : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)levelOfDetailWithGeometry:(nullable SCNGeometry *)geometry screenSpaceRadius:(CGFloat)radius;
+ (nonnull instancetype)levelOfDetailWithGeometry:(nullable SCNGeometry *)geometry worldSpaceDistance:(CGFloat)distance;
@property (readonly, nullable) SCNGeometry *geometry;
@property (readonly) CGFloat screenSpaceRadius;
@property (readonly) CGFloat worldSpaceDistance;
@end

#ifdef __cplusplus
}
#endif
