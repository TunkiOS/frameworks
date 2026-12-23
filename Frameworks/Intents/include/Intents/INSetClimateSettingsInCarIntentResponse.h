#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetClimateSettingsInCarIntentResponseCode : NSInteger;
typedef enum INSetClimateSettingsInCarIntentResponseCode INSetClimateSettingsInCarIntentResponseCode;

/// What can become of a request to set climate settings in car.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INSetClimateSettingsInCarIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSetClimateSettingsInCarIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSetClimateSettingsInCarIntentResponseCodeReady,
    /// It is being done.
    INSetClimateSettingsInCarIntentResponseCodeInProgress,
    /// It was done.
    INSetClimateSettingsInCarIntentResponseCodeSuccess,
    /// It failed.
    INSetClimateSettingsInCarIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSetClimateSettingsInCarIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to set climate settings in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetClimateSettingsInCarIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSetClimateSettingsInCarIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSetClimateSettingsInCarIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
