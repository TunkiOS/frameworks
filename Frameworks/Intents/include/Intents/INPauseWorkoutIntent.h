#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPauseWorkoutIntent : INIntent
- (nonnull instancetype)initWithWorkoutName:(nullable INSpeakableString *)workoutName __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INSpeakableString *workoutName;
@end

@class INPauseWorkoutIntentResponse;

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INPauseWorkoutIntentHandling <NSObject>
- (void)handlePauseWorkout:(nonnull INPauseWorkoutIntent *)intent completion:(nonnull void (^)(INPauseWorkoutIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmPauseWorkout:(nonnull INPauseWorkoutIntent *)intent completion:(nonnull void (^)(INPauseWorkoutIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveWorkoutNameForPauseWorkout:(nonnull INPauseWorkoutIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveWorkoutName(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
