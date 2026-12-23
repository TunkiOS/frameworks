#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetProfileInCarIntentResponseCode : NSInteger;
typedef enum INSetProfileInCarIntentResponseCode INSetProfileInCarIntentResponseCode;

/// What can become of a request to set profile in car.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INSetProfileInCarIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSetProfileInCarIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSetProfileInCarIntentResponseCodeReady,
    /// It is being done.
    INSetProfileInCarIntentResponseCodeInProgress,
    /// It was done.
    INSetProfileInCarIntentResponseCodeSuccess,
    /// It failed.
    INSetProfileInCarIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSetProfileInCarIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to set profile in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetProfileInCarIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSetProfileInCarIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSetProfileInCarIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
