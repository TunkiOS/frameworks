#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetRadioStationIntentResponseCode : NSInteger;
typedef enum INSetRadioStationIntentResponseCode INSetRadioStationIntentResponseCode;

/// What can become of a request to set radio station.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INSetRadioStationIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSetRadioStationIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSetRadioStationIntentResponseCodeReady,
    /// It is being done.
    INSetRadioStationIntentResponseCodeInProgress,
    /// It was done.
    INSetRadioStationIntentResponseCodeSuccess,
    /// It failed.
    INSetRadioStationIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSetRadioStationIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: not subscribed.
    INSetRadioStationIntentResponseCodeFailureNotSubscribed
};

/// The answer to a request to set radio station.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetRadioStationIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSetRadioStationIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSetRadioStationIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
