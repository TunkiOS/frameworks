#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKAgent;
@class GKPath;
@class GKObstacle;

#ifdef __cplusplus
extern "C" {
#endif

/// One thing that an agent tries to do.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGoal : NSObject <NSCopying>
/// To move toward where another agent is.
+ (nonnull instancetype)goalToSeekAgent:(nonnull GKAgent *)agent;
/// To move away from where another agent is.
+ (nonnull instancetype)goalToFleeAgent:(nonnull GKAgent *)agent;
/// Not to run into obstacles that the agent would reach within a time in seconds.
+ (nonnull instancetype)goalToAvoidObstacles:(nonnull NSArray<GKObstacle *> *)obstacles maxPredictionTime:(NSTimeInterval)maxPredictionTime;
/// Not to run into other agents that it would meet within a time in seconds.
+ (nonnull instancetype)goalToAvoidAgents:(nonnull NSArray<GKAgent *> *)agents maxPredictionTime:(NSTimeInterval)maxPredictionTime;
/// To keep away from the agents of a group that are within a distance, and an angle in radians from its direction.
+ (nonnull instancetype)goalToSeparateFromAgents:(nonnull NSArray<GKAgent *> *)agents maxDistance:(float)maxDistance maxAngle:(float)maxAngle;
/// To take the direction of the agents of a group that are within a distance and an angle in radians.
+ (nonnull instancetype)goalToAlignWithAgents:(nonnull NSArray<GKAgent *> *)agents maxDistance:(float)maxDistance maxAngle:(float)maxAngle;
/// To stay near the middle of the agents of a group that are within a distance and an angle in radians.
+ (nonnull instancetype)goalToCohereWithAgents:(nonnull NSArray<GKAgent *> *)agents maxDistance:(float)maxDistance maxAngle:(float)maxAngle;
/// To go as fast as a speed.
+ (nonnull instancetype)goalToReachTargetSpeed:(float)targetSpeed;
/// To turn a little one way and the other at random. The number says how quickly the direction can change.
+ (nonnull instancetype)goalToWander:(float)speed;
/// To meet another agent where it will be, looking ahead at most a time in seconds.
+ (nonnull instancetype)goalToInterceptAgent:(nonnull GKAgent *)target maxPredictionTime:(NSTimeInterval)maxPredictionTime;
/// To move along a path, from its start or toward it, looking ahead a time in seconds.
+ (nonnull instancetype)goalToFollowPath:(nonnull GKPath *)path maxPredictionTime:(NSTimeInterval)maxPredictionTime forward:(BOOL)forward;
/// To come back to a path that it would leave within a time in seconds.
+ (nonnull instancetype)goalToStayOnPath:(nonnull GKPath *)path maxPredictionTime:(NSTimeInterval)maxPredictionTime;
@end

#ifdef __cplusplus
}
#endif
