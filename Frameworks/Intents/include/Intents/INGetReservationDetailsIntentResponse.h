#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INReservation;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetReservationDetailsIntentResponseCode : NSInteger;
typedef enum INGetReservationDetailsIntentResponseCode INGetReservationDetailsIntentResponseCode;

enum API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos) INGetReservationDetailsIntentResponseCode : NSInteger {
    INGetReservationDetailsIntentResponseCodeUnspecified = 0,
    INGetReservationDetailsIntentResponseCodeReady,
    INGetReservationDetailsIntentResponseCodeInProgress,
    INGetReservationDetailsIntentResponseCodeSuccess,
    INGetReservationDetailsIntentResponseCodeFailure,
    INGetReservationDetailsIntentResponseCodeFailureRequiringAppLaunch
};

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INGetReservationDetailsIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INGetReservationDetailsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INGetReservationDetailsIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) NSArray<INReservation *> *reservations;
@end

#ifdef __cplusplus
}
#endif
