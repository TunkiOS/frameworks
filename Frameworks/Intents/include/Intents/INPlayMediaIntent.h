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

API_AVAILABLE(ios(12.0), watchos(5.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INPlayMediaIntent : INIntent
- (nonnull instancetype)initWithMediaItems:(nullable NSArray<INMediaItem *> *)mediaItems mediaContainer:(nullable INMediaItem *)mediaContainer playShuffled:(nullable NSNumber *)playShuffled playbackRepeatMode:(INPlaybackRepeatMode)playbackRepeatMode resumePlayback:(nullable NSNumber *)resumePlayback playbackQueueLocation:(INPlaybackQueueLocation)playbackQueueLocation playbackSpeed:(nullable NSNumber *)playbackSpeed mediaSearch:(nullable INMediaSearch *)mediaSearch __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(13.0), watchos(6.0), macos(10.15));
@property (readonly, copy, atomic, nullable) NSArray<INMediaItem *> *mediaItems;
@property (readonly, copy, atomic, nullable) INMediaItem *mediaContainer;
@property (readonly, copy, atomic, nullable) NSNumber *playShuffled __attribute__((swift_private));
@property (readonly, assign, atomic) INPlaybackRepeatMode playbackRepeatMode;
@property (readonly, copy, atomic, nullable) NSNumber *resumePlayback __attribute__((swift_private));
@property (readonly, assign, atomic) INPlaybackQueueLocation playbackQueueLocation API_AVAILABLE(ios(13.0), watchos(6.0));
@property (readonly, copy, atomic, nullable) NSNumber *playbackSpeed __attribute__((swift_private)) API_AVAILABLE(ios(13.0), watchos(6.0));
@property (readonly, copy, atomic, nullable) INMediaSearch *mediaSearch API_AVAILABLE(ios(13.0), watchos(6.0));
@end

@class INPlayMediaIntentResponse;

API_AVAILABLE(ios(12.0), tvos(14.0), watchos(5.0)) API_UNAVAILABLE(macos)
@protocol INPlayMediaIntentHandling <NSObject>
- (void)handlePlayMedia:(nonnull INPlayMediaIntent *)intent completion:(nonnull void (^)(INPlayMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmPlayMedia:(nonnull INPlayMediaIntent *)intent completion:(nonnull void (^)(INPlayMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveMediaItemsForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPlayMediaMediaItemResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveMediaItems(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
- (void)resolvePlayShuffledForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePlayShuffled(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
- (void)resolvePlaybackRepeatModeForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(INPlaybackRepeatModeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePlaybackRepeatMode(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
- (void)resolveResumePlaybackForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveResumePlayback(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
- (void)resolvePlaybackQueueLocationForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(INPlaybackQueueLocationResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePlaybackQueueLocation(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
- (void)resolvePlaybackSpeedForPlayMedia:(nonnull INPlayMediaIntent *)intent withCompletion:(nonnull void (^)(INPlayMediaPlaybackSpeedResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePlaybackSpeed(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
