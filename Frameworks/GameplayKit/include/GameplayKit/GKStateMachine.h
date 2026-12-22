#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKit.h>

@class GKState;

#ifdef __cplusplus
extern "C" {
#endif

/// States of which one is current, and the rules of how it can change.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKStateMachine : NSObject
/// The state that the machine is in. There is none at first.
@property (readonly, nonatomic, nullable) GKState *currentState;
/// Makes a machine of states, one of each class.
+ (nonnull instancetype)stateMachineWithStates:(nonnull NSArray<GKState *> *)states;
/// Makes a machine of states, one of each class.
- (nonnull instancetype)initWithStates:(nonnull NSArray<GKState *> *)states __attribute__((objc_designated_initializer));
/// Updates the current state by a time in seconds.
- (void)updateWithDeltaTime:(NSTimeInterval)sec;
/// The machine's state of a class.
- (nullable GKState *)stateForClass:(nonnull Class)stateClass NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// Whether the current state allows one of a class to be next. If there is no current state, all are allowed.
- (BOOL)canEnterState:(nonnull Class)stateClass;
/// Goes to the state of a class if that is allowed, and returns whether it was.
- (BOOL)enterState:(nonnull Class)stateClass;
@end

#ifdef __cplusplus
}
#endif
