#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INResumeWorkoutIntentResponseCode : NSInteger;
typedef enum INResumeWorkoutIntentResponseCode INResumeWorkoutIntentResponseCode;

/// What can become of a request to resume workout.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INResumeWorkoutIntentResponseCode : NSInteger {
    /// Nothing was said.
    INResumeWorkoutIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INResumeWorkoutIntentResponseCodeReady,
    /// The app does the rest.
    INResumeWorkoutIntentResponseCodeContinueInApp,
    /// It failed.
    INResumeWorkoutIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INResumeWorkoutIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: no matching workout.
    INResumeWorkoutIntentResponseCodeFailureNoMatchingWorkout,
    /// The app does the rest.
    INResumeWorkoutIntentResponseCodeHandleInApp API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos),
    /// It was done.
    INResumeWorkoutIntentResponseCodeSuccess API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos)
};

/// The answer to a request to resume workout.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INResumeWorkoutIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INResumeWorkoutIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INResumeWorkoutIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
