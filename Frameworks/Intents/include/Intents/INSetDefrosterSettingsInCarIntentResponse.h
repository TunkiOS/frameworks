#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetDefrosterSettingsInCarIntentResponseCode : NSInteger;
typedef enum INSetDefrosterSettingsInCarIntentResponseCode INSetDefrosterSettingsInCarIntentResponseCode;

/// What can become of a request to set defroster settings in car.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INSetDefrosterSettingsInCarIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSetDefrosterSettingsInCarIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSetDefrosterSettingsInCarIntentResponseCodeReady,
    /// It is being done.
    INSetDefrosterSettingsInCarIntentResponseCodeInProgress,
    /// It was done.
    INSetDefrosterSettingsInCarIntentResponseCodeSuccess,
    /// It failed.
    INSetDefrosterSettingsInCarIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSetDefrosterSettingsInCarIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to set defroster settings in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetDefrosterSettingsInCarIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSetDefrosterSettingsInCarIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSetDefrosterSettingsInCarIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
