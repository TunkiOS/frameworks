#pragma once
#include <os/availability.h>
#import <Intents/INDoubleResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPlayMediaPlaybackSpeedUnsupportedReason : NSInteger;
typedef enum INPlayMediaPlaybackSpeedUnsupportedReason INPlayMediaPlaybackSpeedUnsupportedReason;

/// Why the playback speed in a request can't be used.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INPlayMediaPlaybackSpeedUnsupportedReason : NSInteger {
    /// Below minimum.
    INPlayMediaPlaybackSpeedUnsupportedReasonBelowMinimum = 1,
    /// Above maximum.
    INPlayMediaPlaybackSpeedUnsupportedReasonAboveMaximum
};

/// What an app makes of the playback speed in a request of one kind.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INPlayMediaPlaybackSpeedResolutionResult : INDoubleResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INPlayMediaPlaybackSpeedUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithDoubleResolutionResult:(nonnull INDoubleResolutionResult *)doubleResolutionResult;
@end

#ifdef __cplusplus
}
#endif
