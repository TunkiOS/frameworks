#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INCurrencyAmount;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCancelRideIntentResponseCode : NSInteger;
typedef enum INCancelRideIntentResponseCode INCancelRideIntentResponseCode;

enum API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos) INCancelRideIntentResponseCode : NSInteger {
    INCancelRideIntentResponseCodeUnspecified = 0,
    INCancelRideIntentResponseCodeReady,
    INCancelRideIntentResponseCodeSuccess,
    INCancelRideIntentResponseCodeFailure
};

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos)
@interface INCancelRideIntentResponse : INIntentResponse
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INCancelRideIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INCancelRideIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *cancellationFee;
@property (readwrite, copy, atomic, nullable) NSDateComponents *cancellationFeeThreshold;
@end

#ifdef __cplusplus
}
#endif
