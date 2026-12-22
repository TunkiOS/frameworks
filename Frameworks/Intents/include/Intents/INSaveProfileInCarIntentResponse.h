#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSaveProfileInCarIntentResponseCode : NSInteger;
typedef enum INSaveProfileInCarIntentResponseCode INSaveProfileInCarIntentResponseCode;

enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INSaveProfileInCarIntentResponseCode : NSInteger {
    INSaveProfileInCarIntentResponseCodeUnspecified = 0,
    INSaveProfileInCarIntentResponseCodeReady,
    INSaveProfileInCarIntentResponseCodeInProgress,
    INSaveProfileInCarIntentResponseCodeSuccess,
    INSaveProfileInCarIntentResponseCodeFailure,
    INSaveProfileInCarIntentResponseCodeFailureRequiringAppLaunch
};

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSaveProfileInCarIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INSaveProfileInCarIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INSaveProfileInCarIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
