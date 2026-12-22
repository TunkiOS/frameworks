#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetMessageAttributeIntentResponseCode : NSInteger;
typedef enum INSetMessageAttributeIntentResponseCode INSetMessageAttributeIntentResponseCode;

/// What can become of a request to set message attribute.
enum API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos) INSetMessageAttributeIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSetMessageAttributeIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSetMessageAttributeIntentResponseCodeReady,
    /// It is being done.
    INSetMessageAttributeIntentResponseCodeInProgress,
    /// It was done.
    INSetMessageAttributeIntentResponseCodeSuccess,
    /// It failed.
    INSetMessageAttributeIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSetMessageAttributeIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: message not found.
    INSetMessageAttributeIntentResponseCodeFailureMessageNotFound,
    /// It failed: message attribute not set.
    INSetMessageAttributeIntentResponseCodeFailureMessageAttributeNotSet
};

/// The answer to a request to set message attribute.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetMessageAttributeIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSetMessageAttributeIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSetMessageAttributeIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
