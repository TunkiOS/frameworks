#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INReservation;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetReservationDetailsIntentResponseCode : NSInteger;
typedef enum INGetReservationDetailsIntentResponseCode INGetReservationDetailsIntentResponseCode;

/// What can become of a request to get reservation details.
enum API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos) INGetReservationDetailsIntentResponseCode : NSInteger {
    /// Nothing was said.
    INGetReservationDetailsIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INGetReservationDetailsIntentResponseCodeReady,
    /// It is being done.
    INGetReservationDetailsIntentResponseCodeInProgress,
    /// It was done.
    INGetReservationDetailsIntentResponseCodeSuccess,
    /// It failed.
    INGetReservationDetailsIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INGetReservationDetailsIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to get reservation details.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INGetReservationDetailsIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INGetReservationDetailsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INGetReservationDetailsIntentResponseCode code;
/// The reservations.
@property (readwrite, copy, atomic, nullable) NSArray<INReservation *> *reservations;
@end

#ifdef __cplusplus
}
#endif
