#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INImage;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetVisualCodeIntentResponseCode : NSInteger;
typedef enum INGetVisualCodeIntentResponseCode INGetVisualCodeIntentResponseCode;

/// What can become of a request to get visual code.
enum API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos) INGetVisualCodeIntentResponseCode : NSInteger {
    /// Nothing was said.
    INGetVisualCodeIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INGetVisualCodeIntentResponseCodeReady,
    /// The app does the rest.
    INGetVisualCodeIntentResponseCodeContinueInApp,
    /// It is being done.
    INGetVisualCodeIntentResponseCodeInProgress,
    /// It was done.
    INGetVisualCodeIntentResponseCodeSuccess,
    /// It failed.
    INGetVisualCodeIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INGetVisualCodeIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: app configuration required.
    INGetVisualCodeIntentResponseCodeFailureAppConfigurationRequired
};

/// The answer to a request to get visual code.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INGetVisualCodeIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INGetVisualCodeIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INGetVisualCodeIntentResponseCode code;
/// The visual code image.
@property (readwrite, copy, atomic, nullable) INImage *visualCodeImage;
@end

#ifdef __cplusplus
}
#endif
