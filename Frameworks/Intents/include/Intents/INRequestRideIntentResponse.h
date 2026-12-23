#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INRideStatus;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRequestRideIntentResponseCode : NSInteger;
typedef enum INRequestRideIntentResponseCode INRequestRideIntentResponseCode;

/// What can become of a request to request ride.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INRequestRideIntentResponseCode : NSInteger {
    /// Nothing was said.
    INRequestRideIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INRequestRideIntentResponseCodeReady,
    /// It is being done.
    INRequestRideIntentResponseCodeInProgress API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)),
    /// It was done.
    INRequestRideIntentResponseCodeSuccess,
    /// It failed.
    INRequestRideIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INRequestRideIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed, and the app has to be opened: must verify credentials.
    INRequestRideIntentResponseCodeFailureRequiringAppLaunchMustVerifyCredentials,
    /// It failed, and the app has to be opened: no service in area.
    INRequestRideIntentResponseCodeFailureRequiringAppLaunchNoServiceInArea,
    /// It failed, and the app has to be opened: service temporarily unavailable.
    INRequestRideIntentResponseCodeFailureRequiringAppLaunchServiceTemporarilyUnavailable,
    /// It failed, and the app has to be opened: previous ride needs completion.
    INRequestRideIntentResponseCodeFailureRequiringAppLaunchPreviousRideNeedsCompletion,
    /// It failed, and the app has to be opened: ride scheduled too far.
    INRequestRideIntentResponseCodeFailureRequiringAppLaunchRideScheduledTooFar API_AVAILABLE(ios(12.0), watchos(5.0))
};

/// The answer to a request to request ride.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INRequestRideIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INRequestRideIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INRequestRideIntentResponseCode code;
/// The ride status.
@property (readwrite, copy, atomic, nullable) INRideStatus *rideStatus;
@end

#ifdef __cplusplus
}
#endif
