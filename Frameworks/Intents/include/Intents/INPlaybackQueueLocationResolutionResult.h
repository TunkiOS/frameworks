#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INPlaybackQueueLocation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the playback queue location in a request.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INPlaybackQueueLocationResolutionResult : INIntentResolutionResult
/// It is this playback queue location.
+ (nonnull instancetype)successWithResolvedPlaybackQueueLocation:(INPlaybackQueueLocation)resolvedPlaybackQueueLocation __attribute__((swift_name("success(with:)")));
/// It may be this playback queue location. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithPlaybackQueueLocationToConfirm:(INPlaybackQueueLocation)playbackQueueLocationToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
