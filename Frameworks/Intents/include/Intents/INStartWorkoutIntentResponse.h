#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartWorkoutIntentResponseCode : NSInteger;
typedef enum INStartWorkoutIntentResponseCode INStartWorkoutIntentResponseCode;

/// What can become of a request to start workout.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INStartWorkoutIntentResponseCode : NSInteger {
    /// Nothing was said.
    INStartWorkoutIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INStartWorkoutIntentResponseCodeReady,
    /// The app does the rest.
    INStartWorkoutIntentResponseCodeContinueInApp,
    /// It failed.
    INStartWorkoutIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INStartWorkoutIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: ongoing workout.
    INStartWorkoutIntentResponseCodeFailureOngoingWorkout,
    /// It failed: no matching workout.
    INStartWorkoutIntentResponseCodeFailureNoMatchingWorkout,
    /// The app does the rest.
    INStartWorkoutIntentResponseCodeHandleInApp API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos),
    /// It was done.
    INStartWorkoutIntentResponseCodeSuccess API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos)
};

/// The answer to a request to start workout.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INStartWorkoutIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INStartWorkoutIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INStartWorkoutIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
