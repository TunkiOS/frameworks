#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKit.h>

@class GKStateMachine;

#ifdef __cplusplus
extern "C" {
#endif

/// One of the states of a machine. Programs make a subclass for each.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKState : NSObject
/// The machine that the state is a part of.
@property (readonly, nonatomic, weak, nullable) GKStateMachine *stateMachine;
/// Makes a state.
+ (nonnull instancetype)state;
/// Makes a state.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Whether the machine may go from here to a state of a class. It may, unless a subclass says otherwise.
- (BOOL)isValidNextState:(nonnull Class)stateClass;
/// The machine has come to this state, from another or from none.
- (void)didEnterWithPreviousState:(nullable GKState *)previousState;
/// Does the work of one step while the machine is in this state.
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
/// The machine is about to leave this state for another.
- (void)willExitWithNextState:(nonnull GKState *)nextState;
@end

#ifdef __cplusplus
}
#endif
