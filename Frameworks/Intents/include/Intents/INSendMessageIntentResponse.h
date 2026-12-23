#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INMessage;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSendMessageIntentResponseCode : NSInteger;
typedef enum INSendMessageIntentResponseCode INSendMessageIntentResponseCode;

/// What can become of a request to send message.
enum API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos) INSendMessageIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSendMessageIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSendMessageIntentResponseCodeReady,
    /// It is being done.
    INSendMessageIntentResponseCodeInProgress,
    /// It was done.
    INSendMessageIntentResponseCodeSuccess,
    /// It failed.
    INSendMessageIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSendMessageIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: message service not available.
    INSendMessageIntentResponseCodeFailureMessageServiceNotAvailable,
    /// It failed, because the user has to sign in in the app.
    INSendMessageIntentResponseCodeFailureRequiringInAppAuthentication API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
};

/// The answer to a request to send message.
API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INSendMessageIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSendMessageIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSendMessageIntentResponseCode code;
/// The sent messages.
@property (readwrite, copy, atomic, nullable) NSArray<INMessage *> *sentMessages API_AVAILABLE(ios(16.0), watchos(9.0));
@end

#ifdef __cplusplus
}
#endif
