#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INPlaybackRepeatMode.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the playback repeat mode in a request.
API_AVAILABLE(ios(12.0), watchos(5.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INPlaybackRepeatModeResolutionResult : INIntentResolutionResult
/// It is this playback repeat mode.
+ (nonnull instancetype)successWithResolvedPlaybackRepeatMode:(INPlaybackRepeatMode)resolvedPlaybackRepeatMode __attribute__((swift_name("success(with:)")));
/// It may be this playback repeat mode. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithPlaybackRepeatModeToConfirm:(INPlaybackRepeatMode)playbackRepeatModeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
