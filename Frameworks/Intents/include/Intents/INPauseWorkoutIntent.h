#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to pause workout.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPauseWorkoutIntent : INIntent
/// Makes one with its workout name.
- (nonnull instancetype)initWithWorkoutName:(nullable INSpeakableString *)workoutName __attribute__((objc_designated_initializer));
/// The workout name.
@property (readonly, copy, atomic, nullable) INSpeakableString *workoutName;
@end

@class INPauseWorkoutIntentResponse;

/// Something that can pause workout.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INPauseWorkoutIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handlePauseWorkout:(nonnull INPauseWorkoutIntent *)intent completion:(nonnull void (^)(INPauseWorkoutIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmPauseWorkout:(nonnull INPauseWorkoutIntent *)intent completion:(nonnull void (^)(INPauseWorkoutIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the workout name, and calls the block with what the app makes of it.
- (void)resolveWorkoutNameForPauseWorkout:(nonnull INPauseWorkoutIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveWorkoutName(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
