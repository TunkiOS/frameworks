#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INRideStatus;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetRideStatusIntentResponseCode : NSInteger;
typedef enum INGetRideStatusIntentResponseCode INGetRideStatusIntentResponseCode;

/// What can become of a request to get ride status.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INGetRideStatusIntentResponseCode : NSInteger {
    /// Nothing was said.
    INGetRideStatusIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INGetRideStatusIntentResponseCodeReady,
    /// It is being done.
    INGetRideStatusIntentResponseCodeInProgress API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)),
    /// It was done.
    INGetRideStatusIntentResponseCodeSuccess,
    /// It failed.
    INGetRideStatusIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INGetRideStatusIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed, and the app has to be opened: must verify credentials.
    INGetRideStatusIntentResponseCodeFailureRequiringAppLaunchMustVerifyCredentials,
    /// It failed, and the app has to be opened: service temporarily unavailable.
    INGetRideStatusIntentResponseCodeFailureRequiringAppLaunchServiceTemporarilyUnavailable
};

/// The answer to a request to get ride status.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INGetRideStatusIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INGetRideStatusIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INGetRideStatusIntentResponseCode code;
/// The ride status.
@property (readwrite, copy, atomic, nullable) INRideStatus *rideStatus;
@end

#ifdef __cplusplus
}
#endif
