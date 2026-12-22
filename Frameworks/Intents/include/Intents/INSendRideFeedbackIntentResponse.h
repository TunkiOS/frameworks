#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSendRideFeedbackIntentResponseCode : NSInteger;
typedef enum INSendRideFeedbackIntentResponseCode INSendRideFeedbackIntentResponseCode;

enum API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos) INSendRideFeedbackIntentResponseCode : NSInteger {
    INSendRideFeedbackIntentResponseCodeUnspecified = 0,
    INSendRideFeedbackIntentResponseCodeReady,
    INSendRideFeedbackIntentResponseCodeSuccess,
    INSendRideFeedbackIntentResponseCodeFailure
};

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos)
@interface INSendRideFeedbackIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INSendRideFeedbackIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INSendRideFeedbackIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
