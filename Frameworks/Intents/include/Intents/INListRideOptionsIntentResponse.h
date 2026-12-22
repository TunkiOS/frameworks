#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INPaymentMethod;
@class INRideOption;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INListRideOptionsIntentResponseCode : NSInteger;
typedef enum INListRideOptionsIntentResponseCode INListRideOptionsIntentResponseCode;

/// What can become of a request to list ride options.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INListRideOptionsIntentResponseCode : NSInteger {
    /// Nothing was said.
    INListRideOptionsIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INListRideOptionsIntentResponseCodeReady,
    /// It is being done.
    INListRideOptionsIntentResponseCodeInProgress API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)),
    /// It was done.
    INListRideOptionsIntentResponseCodeSuccess,
    /// It failed.
    INListRideOptionsIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INListRideOptionsIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed, and the app has to be opened: must verify credentials.
    INListRideOptionsIntentResponseCodeFailureRequiringAppLaunchMustVerifyCredentials,
    /// It failed, and the app has to be opened: no service in area.
    INListRideOptionsIntentResponseCodeFailureRequiringAppLaunchNoServiceInArea,
    /// It failed, and the app has to be opened: service temporarily unavailable.
    INListRideOptionsIntentResponseCodeFailureRequiringAppLaunchServiceTemporarilyUnavailable,
    /// It failed, and the app has to be opened: previous ride needs completion.
    INListRideOptionsIntentResponseCodeFailureRequiringAppLaunchPreviousRideNeedsCompletion,
    /// It failed: previous ride needs feedback.
    INListRideOptionsIntentResponseCodeFailurePreviousRideNeedsFeedback API_AVAILABLE(ios(11.0), watchos(4.0))
};

/// The answer to a request to list ride options.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INListRideOptionsIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INListRideOptionsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INListRideOptionsIntentResponseCode code;
/// The ride options.
@property (readwrite, copy, atomic, nullable) NSArray<INRideOption *> *rideOptions;
/// The payment methods.
@property (readwrite, copy, atomic, nullable) NSArray<INPaymentMethod *> *paymentMethods;
/// When it is no longer good.
@property (readwrite, copy, atomic, nullable) NSDate *expirationDate;
@end

#ifdef __cplusplus
}
#endif
