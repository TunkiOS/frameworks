#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INTask;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetTaskAttributeIntentResponseCode : NSInteger;
typedef enum INSetTaskAttributeIntentResponseCode INSetTaskAttributeIntentResponseCode;

enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INSetTaskAttributeIntentResponseCode : NSInteger {
    INSetTaskAttributeIntentResponseCodeUnspecified = 0,
    INSetTaskAttributeIntentResponseCodeReady,
    INSetTaskAttributeIntentResponseCodeInProgress,
    INSetTaskAttributeIntentResponseCodeSuccess,
    INSetTaskAttributeIntentResponseCodeFailure,
    INSetTaskAttributeIntentResponseCodeFailureRequiringAppLaunch
};

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSetTaskAttributeIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INSetTaskAttributeIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INSetTaskAttributeIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) INTask *modifiedTask;
@end

#ifdef __cplusplus
}
#endif
