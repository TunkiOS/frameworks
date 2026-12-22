#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INShareFocusStatusIntentResponseCode : NSInteger;
typedef enum INShareFocusStatusIntentResponseCode INShareFocusStatusIntentResponseCode;

enum API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos) INShareFocusStatusIntentResponseCode : NSInteger {
    INShareFocusStatusIntentResponseCodeUnspecified = 0,
    INShareFocusStatusIntentResponseCodeReady,
    INShareFocusStatusIntentResponseCodeInProgress,
    INShareFocusStatusIntentResponseCodeSuccess,
    INShareFocusStatusIntentResponseCodeFailure,
    INShareFocusStatusIntentResponseCodeFailureRequiringAppLaunch
};

API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@interface INShareFocusStatusIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INShareFocusStatusIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INShareFocusStatusIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
