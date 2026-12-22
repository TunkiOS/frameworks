#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INMediaItem;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSearchForMediaIntentResponseCode : NSInteger;
typedef enum INSearchForMediaIntentResponseCode INSearchForMediaIntentResponseCode;

enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INSearchForMediaIntentResponseCode : NSInteger {
    INSearchForMediaIntentResponseCodeUnspecified = 0,
    INSearchForMediaIntentResponseCodeReady,
    INSearchForMediaIntentResponseCodeContinueInApp,
    INSearchForMediaIntentResponseCodeInProgress,
    INSearchForMediaIntentResponseCodeSuccess,
    INSearchForMediaIntentResponseCodeFailure,
    INSearchForMediaIntentResponseCodeFailureRequiringAppLaunch
};

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INSearchForMediaIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INSearchForMediaIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INSearchForMediaIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) NSArray<INMediaItem *> *mediaItems;
@end

#ifdef __cplusplus
}
#endif
