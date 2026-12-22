#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class CLPlacemark;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartPhotoPlaybackIntentResponseCode : NSInteger;
typedef enum INStartPhotoPlaybackIntentResponseCode INStartPhotoPlaybackIntentResponseCode;

/// What can become of a request to start photo playback.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos) INStartPhotoPlaybackIntentResponseCode : NSInteger {
    /// Nothing was said.
    INStartPhotoPlaybackIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INStartPhotoPlaybackIntentResponseCodeReady,
    /// The app does the rest.
    INStartPhotoPlaybackIntentResponseCodeContinueInApp,
    /// It failed.
    INStartPhotoPlaybackIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INStartPhotoPlaybackIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: app configuration required.
    INStartPhotoPlaybackIntentResponseCodeFailureAppConfigurationRequired
};

/// The answer to a request to start photo playback.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INStartPhotoPlaybackIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INStartPhotoPlaybackIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INStartPhotoPlaybackIntentResponseCode code;
/// How many were found.
@property (readwrite, copy, atomic, nullable) NSNumber *searchResultsCount __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
