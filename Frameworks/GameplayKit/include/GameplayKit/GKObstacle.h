#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something in the way of agents and paths. Its subclasses have the shapes.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKObstacle : NSObject
@end

/// A circle in the way.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKCircleObstacle : GKObstacle
/// The radius of the circle.
@property (assign, nonatomic) float radius;
/// The center of the circle.
@property (assign, nonatomic) vector_float2 position;
/// Makes a circle around the origin.
+ (nonnull instancetype)obstacleWithRadius:(float)radius;
/// Makes a circle around the origin.
- (nonnull instancetype)initWithRadius:(float)radius __attribute__((objc_designated_initializer));
@end

/// A polygon in the way.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKPolygonObstacle : GKObstacle <NSSecureCoding>
/// How many corners the polygon has.
@property (readonly, nonatomic) NSUInteger vertexCount;
/// Makes a polygon with corners, which are copied.
+ (nonnull instancetype)obstacleWithPoints:(nonnull vector_float2 *)points count:(size_t)numPoints __attribute__((swift_private)) NS_REFINED_FOR_SWIFT;
/// Makes a polygon with corners, which are copied.
- (nonnull instancetype)initWithPoints:(nonnull vector_float2 *)points count:(size_t)numPoints __attribute__((objc_designated_initializer)) __attribute__((swift_private)) NS_REFINED_FOR_SWIFT;
/// One of the corners.
- (vector_float2)vertexAtIndex:(NSUInteger)index;
@end

/// A sphere in the way.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKSphereObstacle : GKObstacle
/// The radius of the sphere.
@property (assign, nonatomic) float radius;
/// The center of the sphere.
@property (assign, nonatomic) vector_float3 position;
/// Makes a sphere around the origin.
+ (nonnull instancetype)obstacleWithRadius:(float)radius;
/// Makes a sphere around the origin.
- (nonnull instancetype)initWithRadius:(float)radius __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
