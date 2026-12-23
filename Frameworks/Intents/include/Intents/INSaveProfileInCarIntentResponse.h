#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSaveProfileInCarIntentResponseCode : NSInteger;
typedef enum INSaveProfileInCarIntentResponseCode INSaveProfileInCarIntentResponseCode;

/// What can become of a request to save profile in car.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INSaveProfileInCarIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSaveProfileInCarIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSaveProfileInCarIntentResponseCodeReady,
    /// It is being done.
    INSaveProfileInCarIntentResponseCodeInProgress,
    /// It was done.
    INSaveProfileInCarIntentResponseCodeSuccess,
    /// It failed.
    INSaveProfileInCarIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSaveProfileInCarIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to save profile in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSaveProfileInCarIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSaveProfileInCarIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSaveProfileInCarIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
