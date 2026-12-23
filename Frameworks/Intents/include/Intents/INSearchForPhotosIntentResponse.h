#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class CLPlacemark;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSearchForPhotosIntentResponseCode : NSInteger;
typedef enum INSearchForPhotosIntentResponseCode INSearchForPhotosIntentResponseCode;

/// What can become of a request to search for photos.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos) INSearchForPhotosIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSearchForPhotosIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSearchForPhotosIntentResponseCodeReady,
    /// The app does the rest.
    INSearchForPhotosIntentResponseCodeContinueInApp,
    /// It failed.
    INSearchForPhotosIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSearchForPhotosIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: app configuration required.
    INSearchForPhotosIntentResponseCodeFailureAppConfigurationRequired
};

/// The answer to a request to search for photos.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForPhotosIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSearchForPhotosIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSearchForPhotosIntentResponseCode code;
/// How many were found.
@property (readwrite, copy, atomic, nullable) NSNumber *searchResultsCount __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
