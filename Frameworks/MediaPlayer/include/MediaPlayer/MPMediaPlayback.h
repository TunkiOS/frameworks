#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something that plays.
__attribute__((visibility("default"))) API_AVAILABLE(ios(3.0), tvos(14.0)) API_UNAVAILABLE(macos, watchos)
@protocol MPMediaPlayback
/// Gets ready to play.
- (void)prepareToPlay;
/// Whether it is ready.
@property (readonly, nonatomic) BOOL isPreparedToPlay;
/// Plays, or goes on.
- (void)play;
/// Stops for now.
- (void)pause;
/// Stops.
- (void)stop;
/// Where it is, in seconds.
@property (nonatomic) NSTimeInterval currentPlaybackTime;
/// How fast it plays, where 1 is as usual.
@property (nonatomic) float currentPlaybackRate;
/// Goes forward fast.
- (void)beginSeekingForward;
/// Goes backward fast.
- (void)beginSeekingBackward;
/// Plays as usual again.
- (void)endSeeking;
@end

/// A player is ready to play, or no longer is.
__attribute__((visibility("default"))) extern NSString *const MPMediaPlaybackIsPreparedToPlayDidChangeNotification API_DEPRECATED("No longer supported.", ios(3.2, 9.0));

#ifdef __cplusplus
}
#endif
