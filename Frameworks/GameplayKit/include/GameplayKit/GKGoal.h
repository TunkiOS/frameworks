#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKAgent;
@class GKPath;
@class GKObstacle;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGoal : NSObject <NSCopying>
+ (nonnull instancetype)goalToSeekAgent:(nonnull GKAgent *)agent;
+ (nonnull instancetype)goalToFleeAgent:(nonnull GKAgent *)agent;
+ (nonnull instancetype)goalToAvoidObstacles:(nonnull NSArray<GKObstacle *> *)obstacles maxPredictionTime:(NSTimeInterval)maxPredictionTime;
+ (nonnull instancetype)goalToAvoidAgents:(nonnull NSArray<GKAgent *> *)agents maxPredictionTime:(NSTimeInterval)maxPredictionTime;
+ (nonnull instancetype)goalToSeparateFromAgents:(nonnull NSArray<GKAgent *> *)agents maxDistance:(float)maxDistance maxAngle:(float)maxAngle;
+ (nonnull instancetype)goalToAlignWithAgents:(nonnull NSArray<GKAgent *> *)agents maxDistance:(float)maxDistance maxAngle:(float)maxAngle;
+ (nonnull instancetype)goalToCohereWithAgents:(nonnull NSArray<GKAgent *> *)agents maxDistance:(float)maxDistance maxAngle:(float)maxAngle;
+ (nonnull instancetype)goalToReachTargetSpeed:(float)targetSpeed;
+ (nonnull instancetype)goalToWander:(float)speed;
+ (nonnull instancetype)goalToInterceptAgent:(nonnull GKAgent *)target maxPredictionTime:(NSTimeInterval)maxPredictionTime;
+ (nonnull instancetype)goalToFollowPath:(nonnull GKPath *)path maxPredictionTime:(NSTimeInterval)maxPredictionTime forward:(BOOL)forward;
+ (nonnull instancetype)goalToStayOnPath:(nonnull GKPath *)path maxPredictionTime:(NSTimeInterval)maxPredictionTime;
@end

#ifdef __cplusplus
}
#endif
