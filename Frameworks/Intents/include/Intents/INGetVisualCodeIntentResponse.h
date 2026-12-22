#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INImage;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetVisualCodeIntentResponseCode : NSInteger;
typedef enum INGetVisualCodeIntentResponseCode INGetVisualCodeIntentResponseCode;

enum API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos) INGetVisualCodeIntentResponseCode : NSInteger {
    INGetVisualCodeIntentResponseCodeUnspecified = 0,
    INGetVisualCodeIntentResponseCodeReady,
    INGetVisualCodeIntentResponseCodeContinueInApp,
    INGetVisualCodeIntentResponseCodeInProgress,
    INGetVisualCodeIntentResponseCodeSuccess,
    INGetVisualCodeIntentResponseCodeFailure,
    INGetVisualCodeIntentResponseCodeFailureRequiringAppLaunch,
    INGetVisualCodeIntentResponseCodeFailureAppConfigurationRequired
};

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INGetVisualCodeIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INGetVisualCodeIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INGetVisualCodeIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) INImage *visualCodeImage;
@end

#ifdef __cplusplus
}
#endif
