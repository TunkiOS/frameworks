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

/// Is told when an agent moves, so that it can keep something else, such as a node, in the same place.
@protocol GKAgentDelegate <NSObject>
@optional
/// The agent is about to work out its next move. This is the time to give it a position from elsewhere.
- (void)agentWillUpdate:(nonnull GKAgent *)agent;
/// The agent has moved. Its new position and rotation can be copied to what stands for it.
- (void)agentDidUpdate:(nonnull GKAgent *)agent;
@end

#ifdef __cplusplus
extern "C" {
#endif

/// A component that moves by itself, toward the goals of its behavior and within the limits of its mass, speed and acceleration.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKAgent : GKComponent <NSSecureCoding>
/// What is told before and after each update.
@property (nonatomic, weak, nullable) id<GKAgentDelegate> delegate;
/// The goals that decide where the agent goes. Without one it keeps its speed and direction.
@property (retain, nonatomic, nullable) GKBehavior *behavior;
/// How hard it is to change the agent's motion: a force gives half the acceleration to twice the mass. It is 1 at first.
@property (nonatomic) float mass;
/// The size of the circle or sphere that the agent takes up when others avoid it. It is 0.5 at first.
@property (nonatomic) float radius;
/// How fast the agent goes forward, at most `maxSpeed`.
@property (nonatomic) float speed;
/// The largest force that goals can put on the agent. It is 1 at first.
@property (nonatomic) float maxAcceleration;
/// The highest speed that the agent can reach. It is 1 at first.
@property (nonatomic) float maxSpeed;
@end

/// An agent that moves on a plane.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKAgent2D : GKAgent <NSSecureCoding>
/// Where the agent is.
@property (assign, nonatomic) vector_float2 position;
/// How far the agent goes each second, which follows from its speed and rotation.
@property (readonly, nonatomic) vector_float2 velocity;
/// The direction of the agent in radians, counterclockwise from the x axis.
@property (nonatomic) float rotation;
/// Moves the agent by a time in seconds.
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
@end

/// An agent that moves in space.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKAgent3D : GKAgent
/// Where the agent is.
@property (assign, nonatomic) vector_float3 position;
/// How far the agent goes each second.
@property (readonly, nonatomic) vector_float3 velocity;
/// Whether the agent's side is worked out for a right-handed coordinate system, which is the default.
@property (nonatomic) BOOL rightHanded;
/// The orientation of the agent. The columns are its forward, up and side directions.
@property (assign, nonatomic) matrix_float3x3 rotation;
/// Moves the agent by a time in seconds.
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
@end

#ifdef __cplusplus
}
#endif
