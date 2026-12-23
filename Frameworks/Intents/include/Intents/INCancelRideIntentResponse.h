#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INCurrencyAmount;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCancelRideIntentResponseCode : NSInteger;
typedef enum INCancelRideIntentResponseCode INCancelRideIntentResponseCode;

/// What can become of a request to cancel ride.
enum API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos) INCancelRideIntentResponseCode : NSInteger {
    /// Nothing was said.
    INCancelRideIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INCancelRideIntentResponseCodeReady,
    /// It was done.
    INCancelRideIntentResponseCodeSuccess,
    /// It failed.
    INCancelRideIntentResponseCodeFailure
};

/// The answer to a request to cancel ride.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos)
@interface INCancelRideIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INCancelRideIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INCancelRideIntentResponseCode code;
/// The cancellation fee.
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *cancellationFee;
/// The cancellation fee threshold.
@property (readwrite, copy, atomic, nullable) NSDateComponents *cancellationFeeThreshold;
@end

#ifdef __cplusplus
}
#endif
