#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INUpdateMediaAffinityIntentResponseCode : NSInteger;
typedef enum INUpdateMediaAffinityIntentResponseCode INUpdateMediaAffinityIntentResponseCode;

enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INUpdateMediaAffinityIntentResponseCode : NSInteger {
    INUpdateMediaAffinityIntentResponseCodeUnspecified = 0,
    INUpdateMediaAffinityIntentResponseCodeReady,
    INUpdateMediaAffinityIntentResponseCodeInProgress,
    INUpdateMediaAffinityIntentResponseCodeSuccess,
    INUpdateMediaAffinityIntentResponseCodeFailure,
    INUpdateMediaAffinityIntentResponseCodeFailureRequiringAppLaunch
};

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INUpdateMediaAffinityIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INUpdateMediaAffinityIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INUpdateMediaAffinityIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
