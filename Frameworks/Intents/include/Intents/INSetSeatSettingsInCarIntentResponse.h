#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetSeatSettingsInCarIntentResponseCode : NSInteger;
typedef enum INSetSeatSettingsInCarIntentResponseCode INSetSeatSettingsInCarIntentResponseCode;

/// What can become of a request to set seat settings in car.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INSetSeatSettingsInCarIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSetSeatSettingsInCarIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSetSeatSettingsInCarIntentResponseCodeReady,
    /// It is being done.
    INSetSeatSettingsInCarIntentResponseCodeInProgress,
    /// It was done.
    INSetSeatSettingsInCarIntentResponseCodeSuccess,
    /// It failed.
    INSetSeatSettingsInCarIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSetSeatSettingsInCarIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to set seat settings in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetSeatSettingsInCarIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSetSeatSettingsInCarIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSetSeatSettingsInCarIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
