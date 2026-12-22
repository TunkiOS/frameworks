#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INMessage;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSearchForMessagesIntentResponseCode : NSInteger;
typedef enum INSearchForMessagesIntentResponseCode INSearchForMessagesIntentResponseCode;

enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INSearchForMessagesIntentResponseCode : NSInteger {
    INSearchForMessagesIntentResponseCodeUnspecified = 0,
    INSearchForMessagesIntentResponseCodeReady,
    INSearchForMessagesIntentResponseCodeInProgress,
    INSearchForMessagesIntentResponseCodeSuccess,
    INSearchForMessagesIntentResponseCodeFailure,
    INSearchForMessagesIntentResponseCodeFailureRequiringAppLaunch,
    INSearchForMessagesIntentResponseCodeFailureMessageServiceNotAvailable,
    INSearchForMessagesIntentResponseCodeFailureMessageTooManyResults,
    INSearchForMessagesIntentResponseCodeFailureRequiringInAppAuthentication API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
};

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForMessagesIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INSearchForMessagesIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INSearchForMessagesIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) NSArray<INMessage *> *messages;
@end

#ifdef __cplusplus
}
#endif
