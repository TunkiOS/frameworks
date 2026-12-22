#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INCallAudioRoute.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartAudioCallIntentResponseCode : NSInteger;
typedef enum INStartAudioCallIntentResponseCode INStartAudioCallIntentResponseCode;

enum API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos) INStartAudioCallIntentResponseCode : NSInteger {
    INStartAudioCallIntentResponseCodeUnspecified = 0,
    INStartAudioCallIntentResponseCodeReady,
    INStartAudioCallIntentResponseCodeContinueInApp,
    INStartAudioCallIntentResponseCodeFailure,
    INStartAudioCallIntentResponseCodeFailureRequiringAppLaunch,
    INStartAudioCallIntentResponseCodeFailureAppConfigurationRequired,
    INStartAudioCallIntentResponseCodeFailureCallingServiceNotAvailable,
    INStartAudioCallIntentResponseCodeFailureContactNotSupportedByApp,
    INStartAudioCallIntentResponseCodeFailureNoValidNumber API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos)
};

API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos)
@interface INStartAudioCallIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INStartAudioCallIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INStartAudioCallIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
