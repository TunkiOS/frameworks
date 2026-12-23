#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetCarLockStatusIntentResponseCode : NSInteger;
typedef enum INGetCarLockStatusIntentResponseCode INGetCarLockStatusIntentResponseCode;

/// What can become of a request to get car lock status.
enum API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INGetCarLockStatusIntentResponseCode : NSInteger {
    /// Nothing was said.
    INGetCarLockStatusIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INGetCarLockStatusIntentResponseCodeReady,
    /// It is being done.
    INGetCarLockStatusIntentResponseCodeInProgress,
    /// It was done.
    INGetCarLockStatusIntentResponseCodeSuccess,
    /// It failed.
    INGetCarLockStatusIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INGetCarLockStatusIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to get car lock status.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INGetCarLockStatusIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INGetCarLockStatusIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INGetCarLockStatusIntentResponseCode code;
/// Whether it is locked.
@property (readwrite, copy, atomic, nullable) NSNumber *locked __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
