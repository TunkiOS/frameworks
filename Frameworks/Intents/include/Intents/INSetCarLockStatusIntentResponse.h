#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetCarLockStatusIntentResponseCode : NSInteger;
typedef enum INSetCarLockStatusIntentResponseCode INSetCarLockStatusIntentResponseCode;

/// What can become of a request to set car lock status.
enum API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INSetCarLockStatusIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSetCarLockStatusIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSetCarLockStatusIntentResponseCodeReady,
    /// It is being done.
    INSetCarLockStatusIntentResponseCodeInProgress,
    /// It was done.
    INSetCarLockStatusIntentResponseCodeSuccess,
    /// It failed.
    INSetCarLockStatusIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSetCarLockStatusIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to set car lock status.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSetCarLockStatusIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSetCarLockStatusIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSetCarLockStatusIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
