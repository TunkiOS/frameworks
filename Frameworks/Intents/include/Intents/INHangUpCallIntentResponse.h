#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INHangUpCallIntentResponseCode : NSInteger;
typedef enum INHangUpCallIntentResponseCode INHangUpCallIntentResponseCode;

enum API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos) INHangUpCallIntentResponseCode : NSInteger {
    INHangUpCallIntentResponseCodeUnspecified = 0,
    INHangUpCallIntentResponseCodeReady,
    INHangUpCallIntentResponseCodeInProgress,
    INHangUpCallIntentResponseCodeSuccess,
    INHangUpCallIntentResponseCodeFailure,
    INHangUpCallIntentResponseCodeFailureRequiringAppLaunch,
    INHangUpCallIntentResponseCodeFailureNoCallToHangUp
};

API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos)
@interface INHangUpCallIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INHangUpCallIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INHangUpCallIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
