#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INUpdateMediaAffinityIntentResponseCode : NSInteger;
typedef enum INUpdateMediaAffinityIntentResponseCode INUpdateMediaAffinityIntentResponseCode;

/// What can become of a request to update media affinity.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INUpdateMediaAffinityIntentResponseCode : NSInteger {
    /// Nothing was said.
    INUpdateMediaAffinityIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INUpdateMediaAffinityIntentResponseCodeReady,
    /// It is being done.
    INUpdateMediaAffinityIntentResponseCodeInProgress,
    /// It was done.
    INUpdateMediaAffinityIntentResponseCodeSuccess,
    /// It failed.
    INUpdateMediaAffinityIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INUpdateMediaAffinityIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to update media affinity.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INUpdateMediaAffinityIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INUpdateMediaAffinityIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INUpdateMediaAffinityIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
