#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INRideStatus;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetRideStatusIntentResponseCode : NSInteger;
typedef enum INGetRideStatusIntentResponseCode INGetRideStatusIntentResponseCode;

enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INGetRideStatusIntentResponseCode : NSInteger {
    INGetRideStatusIntentResponseCodeUnspecified = 0,
    INGetRideStatusIntentResponseCodeReady,
    INGetRideStatusIntentResponseCodeInProgress API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)),
    INGetRideStatusIntentResponseCodeSuccess,
    INGetRideStatusIntentResponseCodeFailure,
    INGetRideStatusIntentResponseCodeFailureRequiringAppLaunch,
    INGetRideStatusIntentResponseCodeFailureRequiringAppLaunchMustVerifyCredentials,
    INGetRideStatusIntentResponseCodeFailureRequiringAppLaunchServiceTemporarilyUnavailable
};

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INGetRideStatusIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INGetRideStatusIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INGetRideStatusIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) INRideStatus *rideStatus;
@end

#ifdef __cplusplus
}
#endif
