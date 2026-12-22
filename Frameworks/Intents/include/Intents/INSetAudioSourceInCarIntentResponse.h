#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetAudioSourceInCarIntentResponseCode : NSInteger;
typedef enum INSetAudioSourceInCarIntentResponseCode INSetAudioSourceInCarIntentResponseCode;

/// What can become of a request to set audio source in car.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INSetAudioSourceInCarIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSetAudioSourceInCarIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSetAudioSourceInCarIntentResponseCodeReady,
    /// It is being done.
    INSetAudioSourceInCarIntentResponseCodeInProgress,
    /// It was done.
    INSetAudioSourceInCarIntentResponseCodeSuccess,
    /// It failed.
    INSetAudioSourceInCarIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSetAudioSourceInCarIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to set audio source in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetAudioSourceInCarIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSetAudioSourceInCarIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSetAudioSourceInCarIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
