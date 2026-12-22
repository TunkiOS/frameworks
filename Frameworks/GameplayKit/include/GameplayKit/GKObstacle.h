#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKObstacle : NSObject
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKCircleObstacle : GKObstacle
@property (assign, nonatomic) float radius;
@property (assign, nonatomic) vector_float2 position;
+ (nonnull instancetype)obstacleWithRadius:(float)radius;
- (nonnull instancetype)initWithRadius:(float)radius __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKPolygonObstacle : GKObstacle <NSSecureCoding>
@property (readonly, nonatomic) NSUInteger vertexCount;
+ (nonnull instancetype)obstacleWithPoints:(nonnull vector_float2 *)points count:(size_t)numPoints __attribute__((swift_private));
- (nonnull instancetype)initWithPoints:(nonnull vector_float2 *)points count:(size_t)numPoints __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (vector_float2)vertexAtIndex:(NSUInteger)index;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKSphereObstacle : GKObstacle
@property (assign, nonatomic) float radius;
@property (assign, nonatomic) vector_float3 position;
+ (nonnull instancetype)obstacleWithRadius:(float)radius;
- (nonnull instancetype)initWithRadius:(float)radius __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
