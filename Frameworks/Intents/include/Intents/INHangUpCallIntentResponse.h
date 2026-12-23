#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INHangUpCallIntentResponseCode : NSInteger;
typedef enum INHangUpCallIntentResponseCode INHangUpCallIntentResponseCode;

/// What can become of a request to hang up call.
enum API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos) INHangUpCallIntentResponseCode : NSInteger {
    /// Nothing was said.
    INHangUpCallIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INHangUpCallIntentResponseCodeReady,
    /// It is being done.
    INHangUpCallIntentResponseCodeInProgress,
    /// It was done.
    INHangUpCallIntentResponseCodeSuccess,
    /// It failed.
    INHangUpCallIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INHangUpCallIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: no call to hang up.
    INHangUpCallIntentResponseCodeFailureNoCallToHangUp
};

/// The answer to a request to hang up call.
API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos)
@interface INHangUpCallIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INHangUpCallIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INHangUpCallIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
