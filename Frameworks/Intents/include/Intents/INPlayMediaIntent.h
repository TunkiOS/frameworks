#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INPlaybackQueueLocation.h>
#import <Intents/INPlaybackRepeatMode.h>

@class INBooleanResolutionResult;
@class INMediaItem;
@class INMediaItemResolutionResult;
@class INMediaSearch;
@class INPlayMediaMediaItemResolutionResult;
@class INPlayMediaPlaybackSpeedResolutionResult;
@class INPlaybackQueueLocationResolutionResult;
@class INPlaybackRepeatModeResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to play media.
API_AVAILABLE(ios(12.0), watchos(5.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INPlayMediaIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithMediaItems:(nullable NSArray<INMediaItem *> *)mediaItems mediaContainer:(nullable INMediaItem *)mediaContainer playShuffled:(nullable NSNumber *)playShuffled playbackRepeatMode:(INPlaybackRepeatMode)playbackRepeatMode resumePlayback:(nullable NSNumber *)resumePlayback playbackQueueLocation:(INPlaybackQueueLocation)playbackQueueLocation playbackSpeed:(nullable NSNumber *)playbackSpeed mediaSearch:(nullable INMediaSearch *)mediaSearch __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(13.0), watchos(6.0), macos(10.15));
/// The media items.
@property (readonly, copy, atomic, nullable) NSArray<INMediaItem *> *mediaItems;
/// The media container.
@property (readonly, copy, atomic, nullable) INMediaItem *mediaContainer;
/// Whether to play in any order.
@property (readonly, copy, atomic, nullable) NSNumber *playShuffled __attribute__((swift_private));
/// The playback repeat mode.
@property (readonly, assign, atomic) INPlaybackRepeatMode playbackRepeatMode;
/// Whether to go on where the user stopped.
@property (readonly, copy, atomic, nullable) NSNumber *resumePlayback __attribute__((swift_private));
/// The playback queue location.
@property (readonly, assign, atomic) INPlaybackQueueLocation playbackQueueLocation API_AVAILABLE(ios(13.0), watchos(6.0));
/// The playback speed.
@property (readonly, copy, atomic, nullable) NSNumber *playbackSpeed __attribute__((swift_private)) API_AVAILABLE(ios(13.0), watchos(6.0));
/// The media search.
@property (readonly, copy, atomic, nullable) INMediaSearch *mediaSearch API_AVAILABLE(ios(13.0), watchos(6.0));
@end

@class INPlayMediaIntentResponse;

/// Something that can play media.
API_AVAILABLE(ios(12.0), tvos(14.0), watchos(5.0)) API_UNAVAILABLE(macos)
@protocol INPlayMediaIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handlePlayMedia:(nonnull INPlayMediaIntent *)intent completion:(nonnull void (^)(INPlayMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmPlayMedia:(nonnull INPlayMediaIntent *)intent completion:(nonnull void (^)(INPlayMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the media items, and calls the block with what the app makes of it.
- (void)resolveMediaItemsForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPlayMediaMediaItemResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveMediaItems(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
/// Looks at the play shuffled, and calls the block with what the app makes of it.
- (void)resolvePlayShuffledForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePlayShuffled(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
/// Looks at the playback repeat mode, and calls the block with what the app makes of it.
- (void)resolvePlaybackRepeatModeForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(INPlaybackRepeatModeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePlaybackRepeatMode(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
/// Looks at the resume playback, and calls the block with what the app makes of it.
- (void)resolveResumePlaybackForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveResumePlayback(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
/// Looks at the playback queue location, and calls the block with what the app makes of it.
- (void)resolvePlaybackQueueLocationForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(INPlaybackQueueLocationResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePlaybackQueueLocation(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
/// Looks at the playback speed, and calls the block with what the app makes of it.
- (void)resolvePlaybackSpeedForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(INPlayMediaPlaybackSpeedResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePlaybackSpeed(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
