#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INEndWorkoutIntentResponseCode : NSInteger;
typedef enum INEndWorkoutIntentResponseCode INEndWorkoutIntentResponseCode;

/// What can become of a request to end workout.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INEndWorkoutIntentResponseCode : NSInteger {
    /// Nothing was said.
    INEndWorkoutIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INEndWorkoutIntentResponseCodeReady,
    /// The app does the rest.
    INEndWorkoutIntentResponseCodeContinueInApp,
    /// It failed.
    INEndWorkoutIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INEndWorkoutIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: no matching workout.
    INEndWorkoutIntentResponseCodeFailureNoMatchingWorkout,
    /// The app does the rest.
    INEndWorkoutIntentResponseCodeHandleInApp API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos),
    /// It was done.
    INEndWorkoutIntentResponseCodeSuccess API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos)
};

/// The answer to a request to end workout.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INEndWorkoutIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INEndWorkoutIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INEndWorkoutIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
