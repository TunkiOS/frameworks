#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INUnsendMessagesIntentResponseCode : NSInteger;
typedef enum INUnsendMessagesIntentResponseCode INUnsendMessagesIntentResponseCode;

enum API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos) INUnsendMessagesIntentResponseCode : NSInteger {
    INUnsendMessagesIntentResponseCodeUnspecified = 0,
    INUnsendMessagesIntentResponseCodeReady,
    INUnsendMessagesIntentResponseCodeInProgress,
    INUnsendMessagesIntentResponseCodeSuccess,
    INUnsendMessagesIntentResponseCodeFailure,
    INUnsendMessagesIntentResponseCodeFailureRequiringAppLaunch,
    INUnsendMessagesIntentResponseCodeFailureMessageNotFound,
    INUnsendMessagesIntentResponseCodeFailurePastUnsendTimeLimit,
    INUnsendMessagesIntentResponseCodeFailureMessageTypeUnsupported,
    INUnsendMessagesIntentResponseCodeFailureUnsupportedOnService,
    INUnsendMessagesIntentResponseCodeFailureMessageServiceNotAvailable,
    INUnsendMessagesIntentResponseCodeFailureRequiringInAppAuthentication API_UNAVAILABLE(tvos)
};

API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
@interface INUnsendMessagesIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INUnsendMessagesIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INUnsendMessagesIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
