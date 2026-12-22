#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSendRideFeedbackIntentResponseCode : NSInteger;
typedef enum INSendRideFeedbackIntentResponseCode INSendRideFeedbackIntentResponseCode;

/// What can become of a request to send ride feedback.
enum API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos) INSendRideFeedbackIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSendRideFeedbackIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSendRideFeedbackIntentResponseCodeReady,
    /// It was done.
    INSendRideFeedbackIntentResponseCodeSuccess,
    /// It failed.
    INSendRideFeedbackIntentResponseCodeFailure
};

/// The answer to a request to send ride feedback.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos)
@interface INSendRideFeedbackIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSendRideFeedbackIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSendRideFeedbackIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
