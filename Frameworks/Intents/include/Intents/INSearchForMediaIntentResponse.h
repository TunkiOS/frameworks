#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INMediaItem;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSearchForMediaIntentResponseCode : NSInteger;
typedef enum INSearchForMediaIntentResponseCode INSearchForMediaIntentResponseCode;

/// What can become of a request to search for media.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INSearchForMediaIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSearchForMediaIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSearchForMediaIntentResponseCodeReady,
    /// The app does the rest.
    INSearchForMediaIntentResponseCodeContinueInApp,
    /// It is being done.
    INSearchForMediaIntentResponseCodeInProgress,
    /// It was done.
    INSearchForMediaIntentResponseCodeSuccess,
    /// It failed.
    INSearchForMediaIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSearchForMediaIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to search for media.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INSearchForMediaIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSearchForMediaIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSearchForMediaIntentResponseCode code;
/// The media items.
@property (readwrite, copy, atomic, nullable) NSArray<INMediaItem *> *mediaItems;
@end

#ifdef __cplusplus
}
#endif
