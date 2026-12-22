#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKit.h>

@class GKState;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKStateMachine : NSObject
@property (readonly, nonatomic, nullable) GKState *currentState;
+ (nonnull instancetype)stateMachineWithStates:(nonnull NSArray<GKState *> *)states;
- (nonnull instancetype)initWithStates:(nonnull NSArray<GKState *> *)states __attribute__((objc_designated_initializer));
- (void)updateWithDeltaTime:(NSTimeInterval)sec;
- (nullable GKState *)stateForClass:(nonnull Class)stateClass NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)canEnterState:(nonnull Class)stateClass;
- (BOOL)enterState:(nonnull Class)stateClass;
@end

#ifdef __cplusplus
}
#endif
