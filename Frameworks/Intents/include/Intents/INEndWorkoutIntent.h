#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to end workout.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INEndWorkoutIntent : INIntent
/// Makes one with its workout name.
- (nonnull instancetype)initWithWorkoutName:(nullable INSpeakableString *)workoutName __attribute__((objc_designated_initializer));
/// The workout name.
@property (readonly, copy, atomic, nullable) INSpeakableString *workoutName;
@end

@class INEndWorkoutIntentResponse;

/// Something that can end workout.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INEndWorkoutIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleEndWorkout:(nonnull INEndWorkoutIntent *)intent completion:(nonnull void (^)(INEndWorkoutIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmEndWorkout:(nonnull INEndWorkoutIntent *)intent completion:(nonnull void (^)(INEndWorkoutIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the workout name, and calls the block with what the app makes of it.
- (void)resolveWorkoutNameForEndWorkout:(nonnull INEndWorkoutIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveWorkoutName(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
