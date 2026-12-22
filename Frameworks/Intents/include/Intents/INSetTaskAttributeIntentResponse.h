#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INTask;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSetTaskAttributeIntentResponseCode : NSInteger;
typedef enum INSetTaskAttributeIntentResponseCode INSetTaskAttributeIntentResponseCode;

/// What can become of a request to set task attribute.
enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INSetTaskAttributeIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSetTaskAttributeIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSetTaskAttributeIntentResponseCodeReady,
    /// It is being done.
    INSetTaskAttributeIntentResponseCodeInProgress,
    /// It was done.
    INSetTaskAttributeIntentResponseCodeSuccess,
    /// It failed.
    INSetTaskAttributeIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSetTaskAttributeIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to set task attribute.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSetTaskAttributeIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSetTaskAttributeIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSetTaskAttributeIntentResponseCode code;
/// The modified task.
@property (readwrite, copy, atomic, nullable) INTask *modifiedTask;
@end

#ifdef __cplusplus
}
#endif
