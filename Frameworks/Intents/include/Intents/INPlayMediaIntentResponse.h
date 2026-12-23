#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPlayMediaIntentResponseCode : NSInteger;
typedef enum INPlayMediaIntentResponseCode INPlayMediaIntentResponseCode;

/// What can become of a request to play media.
enum API_AVAILABLE(ios(12.0), watchos(5.0), tvos(14.0)) API_UNAVAILABLE(macos) INPlayMediaIntentResponseCode : NSInteger {
    /// Nothing was said.
    INPlayMediaIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INPlayMediaIntentResponseCodeReady,
    /// The app does the rest.
    INPlayMediaIntentResponseCodeContinueInApp,
    /// It is being done.
    INPlayMediaIntentResponseCodeInProgress,
    /// It was done.
    INPlayMediaIntentResponseCodeSuccess,
    /// The app does the rest.
    INPlayMediaIntentResponseCodeHandleInApp API_UNAVAILABLE(watchos),
    /// It failed.
    INPlayMediaIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INPlayMediaIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: unknown media type.
    INPlayMediaIntentResponseCodeFailureUnknownMediaType,
    /// It failed: no unplayed content.
    INPlayMediaIntentResponseCodeFailureNoUnplayedContent,
    /// It failed: restricted content.
    INPlayMediaIntentResponseCodeFailureRestrictedContent,
    /// It failed: max stream limit reached.
    INPlayMediaIntentResponseCodeFailureMaxStreamLimitReached API_AVAILABLE(ios(15.4), watchos(8.5), tvos(15.4)) API_UNAVAILABLE(macos)
};

/// The answer to a request to play media.
API_AVAILABLE(ios(12.0), watchos(5.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INPlayMediaIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INPlayMediaIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INPlayMediaIntentResponseCode code;
/// The now playing info.
@property (readwrite, copy, atomic, nullable) NSDictionary<NSString *,id> *nowPlayingInfo;
@end

#ifdef __cplusplus
}
#endif
