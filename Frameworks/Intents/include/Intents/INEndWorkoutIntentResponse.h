#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INEndWorkoutIntentResponseCode : NSInteger;
typedef enum INEndWorkoutIntentResponseCode INEndWorkoutIntentResponseCode;

enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INEndWorkoutIntentResponseCode : NSInteger {
    INEndWorkoutIntentResponseCodeUnspecified = 0,
    INEndWorkoutIntentResponseCodeReady,
    INEndWorkoutIntentResponseCodeContinueInApp,
    INEndWorkoutIntentResponseCodeFailure,
    INEndWorkoutIntentResponseCodeFailureRequiringAppLaunch,
    INEndWorkoutIntentResponseCodeFailureNoMatchingWorkout,
    INEndWorkoutIntentResponseCodeHandleInApp API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos),
    INEndWorkoutIntentResponseCodeSuccess API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos)
};

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INEndWorkoutIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INEndWorkoutIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INEndWorkoutIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
