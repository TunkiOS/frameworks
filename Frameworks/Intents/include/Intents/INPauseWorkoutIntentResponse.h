#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPauseWorkoutIntentResponseCode : NSInteger;
typedef enum INPauseWorkoutIntentResponseCode INPauseWorkoutIntentResponseCode;

/// What can become of a request to pause workout.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INPauseWorkoutIntentResponseCode : NSInteger {
    /// Nothing was said.
    INPauseWorkoutIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INPauseWorkoutIntentResponseCodeReady,
    /// The app does the rest.
    INPauseWorkoutIntentResponseCodeContinueInApp,
    /// It failed.
    INPauseWorkoutIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INPauseWorkoutIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: no matching workout.
    INPauseWorkoutIntentResponseCodeFailureNoMatchingWorkout,
    /// The app does the rest.
    INPauseWorkoutIntentResponseCodeHandleInApp API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos),
    /// It was done.
    INPauseWorkoutIntentResponseCodeSuccess API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos)
};

/// The answer to a request to pause workout.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPauseWorkoutIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INPauseWorkoutIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INPauseWorkoutIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
