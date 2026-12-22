#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <GameplayKit/GKComponent.h>
#import <GameplayKit/GKObstacle.h>
#import <GameplayKit/GKBehavior.h>
#import <GameplayKit/GKGoal.h>

@class GKAgent;
@class GKBehavior;
@class GKPath;

@protocol GKAgentDelegate <NSObject>
@optional
- (void)agentWillUpdate:(nonnull GKAgent *)agent;
- (void)agentDidUpdate:(nonnull GKAgent *)agent;
@end

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKAgent : GKComponent <NSSecureCoding>
@property (nonatomic, weak, nullable) id<GKAgentDelegate> delegate;
@property (retain, nonatomic, nullable) GKBehavior *behavior;
@property (nonatomic) float mass;
@property (nonatomic) float radius;
@property (nonatomic) float speed;
@property (nonatomic) float maxAcceleration;
@property (nonatomic) float maxSpeed;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKAgent2D : GKAgent <NSSecureCoding>
@property (assign, nonatomic) vector_float2 position;
@property (readonly, nonatomic) vector_float2 velocity;
@property (nonatomic) float rotation;
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKAgent3D : GKAgent
@property (assign, nonatomic) vector_float3 position;
@property (readonly, nonatomic) vector_float3 velocity;
@property (nonatomic) BOOL rightHanded;
@property (assign, nonatomic) matrix_float3x3 rotation;
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
@end

#ifdef __cplusplus
}
#endif
