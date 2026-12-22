#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAddMediaIntentResponseCode : NSInteger;
typedef enum INAddMediaIntentResponseCode INAddMediaIntentResponseCode;

/// What can become of a request to add media.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INAddMediaIntentResponseCode : NSInteger {
    /// Nothing was said.
    INAddMediaIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INAddMediaIntentResponseCodeReady,
    /// It is being done.
    INAddMediaIntentResponseCodeInProgress,
    /// It was done.
    INAddMediaIntentResponseCodeSuccess,
    /// The app does the rest.
    INAddMediaIntentResponseCodeHandleInApp API_UNAVAILABLE(watchos),
    /// It failed.
    INAddMediaIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INAddMediaIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to add media.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INAddMediaIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INAddMediaIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INAddMediaIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
