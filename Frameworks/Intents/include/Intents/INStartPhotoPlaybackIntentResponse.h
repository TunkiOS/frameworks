#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class CLPlacemark;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartPhotoPlaybackIntentResponseCode : NSInteger;
typedef enum INStartPhotoPlaybackIntentResponseCode INStartPhotoPlaybackIntentResponseCode;

enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos) INStartPhotoPlaybackIntentResponseCode : NSInteger {
    INStartPhotoPlaybackIntentResponseCodeUnspecified = 0,
    INStartPhotoPlaybackIntentResponseCodeReady,
    INStartPhotoPlaybackIntentResponseCodeContinueInApp,
    INStartPhotoPlaybackIntentResponseCodeFailure,
    INStartPhotoPlaybackIntentResponseCodeFailureRequiringAppLaunch,
    INStartPhotoPlaybackIntentResponseCodeFailureAppConfigurationRequired
};

API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INStartPhotoPlaybackIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INStartPhotoPlaybackIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INStartPhotoPlaybackIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) NSNumber *searchResultsCount __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
