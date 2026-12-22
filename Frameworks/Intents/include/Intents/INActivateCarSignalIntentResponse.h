#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INCarSignalOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INActivateCarSignalIntentResponseCode : NSInteger;
typedef enum INActivateCarSignalIntentResponseCode INActivateCarSignalIntentResponseCode;

/// What can become of a request to activate car signal.
enum API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INActivateCarSignalIntentResponseCode : NSInteger {
    /// Nothing was said.
    INActivateCarSignalIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INActivateCarSignalIntentResponseCodeReady,
    /// It is being done.
    INActivateCarSignalIntentResponseCodeInProgress,
    /// It was done.
    INActivateCarSignalIntentResponseCodeSuccess,
    /// It failed.
    INActivateCarSignalIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INActivateCarSignalIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to activate car signal.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INActivateCarSignalIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INActivateCarSignalIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INActivateCarSignalIntentResponseCode code;
/// The signals.
@property (assign, readwrite, atomic) INCarSignalOptions signals;
@end

#ifdef __cplusplus
}
#endif
