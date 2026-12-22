#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INCallAudioRoute.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartVideoCallIntentResponseCode : NSInteger;
typedef enum INStartVideoCallIntentResponseCode INStartVideoCallIntentResponseCode;

enum API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos) INStartVideoCallIntentResponseCode : NSInteger {
    INStartVideoCallIntentResponseCodeUnspecified = 0,
    INStartVideoCallIntentResponseCodeReady,
    INStartVideoCallIntentResponseCodeContinueInApp,
    INStartVideoCallIntentResponseCodeFailure,
    INStartVideoCallIntentResponseCodeFailureRequiringAppLaunch,
    INStartVideoCallIntentResponseCodeFailureAppConfigurationRequired,
    INStartVideoCallIntentResponseCodeFailureCallingServiceNotAvailable,
    INStartVideoCallIntentResponseCodeFailureContactNotSupportedByApp,
    INStartVideoCallIntentResponseCodeFailureInvalidNumber API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos)
};

API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface INStartVideoCallIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INStartVideoCallIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INStartVideoCallIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
