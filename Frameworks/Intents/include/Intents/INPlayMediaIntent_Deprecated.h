#pragma once
#include <os/availability.h>
#import <Intents/INPlayMediaIntent.h>
#import <Intents/INPlaybackRepeatMode.h>

/// Older ways to make a request to play media.
@interface INPlayMediaIntent(Deprecated)
/// Makes one from the given parts.
- (nonnull instancetype)initWithMediaItems:(nullable NSArray<INMediaItem *> *)mediaItems mediaContainer:(nullable INMediaItem *)mediaContainer playShuffled:(nullable NSNumber *)playShuffled playbackRepeatMode:(INPlaybackRepeatMode)playbackRepeatMode resumePlayback:(nullable NSNumber *)resumePlayback __attribute__((swift_private)) API_DEPRECATED("No longer supported.", ios(12.0, 13.0), watchos(5.0, 6.0));
@end
