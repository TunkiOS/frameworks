#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKit.h>

@class GKStateMachine;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKState : NSObject
@property (readonly, nonatomic, weak, nullable) GKStateMachine *stateMachine;
+ (nonnull instancetype)state;
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (BOOL)isValidNextState:(nonnull Class)stateClass;
- (void)didEnterWithPreviousState:(nullable GKState *)previousState;
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
- (void)willExitWithNextState:(nonnull GKState *)nextState;
@end

#ifdef __cplusplus
}
#endif
