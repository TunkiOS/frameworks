#pragma once
#include <os/availability.h>
#import <Intents/INDoubleResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPlayMediaPlaybackSpeedUnsupportedReason : NSInteger;
typedef enum INPlayMediaPlaybackSpeedUnsupportedReason INPlayMediaPlaybackSpeedUnsupportedReason;

enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INPlayMediaPlaybackSpeedUnsupportedReason : NSInteger {
    INPlayMediaPlaybackSpeedUnsupportedReasonBelowMinimum = 1,
    INPlayMediaPlaybackSpeedUnsupportedReasonAboveMaximum
};

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INPlayMediaPlaybackSpeedResolutionResult : INDoubleResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INPlayMediaPlaybackSpeedUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithDoubleResolutionResult:(nonnull INDoubleResolutionResult *)doubleResolutionResult;
@end

#ifdef __cplusplus
}
#endif
