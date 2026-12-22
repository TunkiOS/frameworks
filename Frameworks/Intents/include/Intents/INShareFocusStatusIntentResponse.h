#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INShareFocusStatusIntentResponseCode : NSInteger;
typedef enum INShareFocusStatusIntentResponseCode INShareFocusStatusIntentResponseCode;

/// What can become of a request to share focus status.
enum API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos) INShareFocusStatusIntentResponseCode : NSInteger {
    /// Nothing was said.
    INShareFocusStatusIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INShareFocusStatusIntentResponseCodeReady,
    /// It is being done.
    INShareFocusStatusIntentResponseCodeInProgress,
    /// It was done.
    INShareFocusStatusIntentResponseCodeSuccess,
    /// It failed.
    INShareFocusStatusIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INShareFocusStatusIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to share focus status.
API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@interface INShareFocusStatusIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INShareFocusStatusIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INShareFocusStatusIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
