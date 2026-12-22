#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INMessage;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSendMessageIntentResponseCode : NSInteger;
typedef enum INSendMessageIntentResponseCode INSendMessageIntentResponseCode;

enum API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos) INSendMessageIntentResponseCode : NSInteger {
    INSendMessageIntentResponseCodeUnspecified = 0,
    INSendMessageIntentResponseCodeReady,
    INSendMessageIntentResponseCodeInProgress,
    INSendMessageIntentResponseCodeSuccess,
    INSendMessageIntentResponseCodeFailure,
    INSendMessageIntentResponseCodeFailureRequiringAppLaunch,
    INSendMessageIntentResponseCodeFailureMessageServiceNotAvailable,
    INSendMessageIntentResponseCodeFailureRequiringInAppAuthentication API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
};

API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INSendMessageIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INSendMessageIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INSendMessageIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) NSArray<INMessage *> *sentMessages API_AVAILABLE(ios(16.0), watchos(9.0));
@end

#ifdef __cplusplus
}
#endif
