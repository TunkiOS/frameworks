#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INCarSignalOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INActivateCarSignalIntentResponseCode : NSInteger;
typedef enum INActivateCarSignalIntentResponseCode INActivateCarSignalIntentResponseCode;

enum API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INActivateCarSignalIntentResponseCode : NSInteger {
    INActivateCarSignalIntentResponseCodeUnspecified = 0,
    INActivateCarSignalIntentResponseCodeReady,
    INActivateCarSignalIntentResponseCodeInProgress,
    INActivateCarSignalIntentResponseCodeSuccess,
    INActivateCarSignalIntentResponseCodeFailure,
    INActivateCarSignalIntentResponseCodeFailureRequiringAppLaunch
};

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INActivateCarSignalIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INActivateCarSignalIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INActivateCarSignalIntentResponseCode code;
@property (assign, readwrite, atomic) INCarSignalOptions signals;
@end

#ifdef __cplusplus
}
#endif
