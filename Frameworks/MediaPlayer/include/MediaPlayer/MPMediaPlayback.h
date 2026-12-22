#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(3.0), tvos(14.0)) API_UNAVAILABLE(macos, watchos)
@protocol MPMediaPlayback
- (void)prepareToPlay;
@property (readonly, nonatomic) BOOL isPreparedToPlay;
- (void)play;
- (void)pause;
- (void)stop;
@property (nonatomic) NSTimeInterval currentPlaybackTime;
@property (nonatomic) float currentPlaybackRate;
- (void)beginSeekingForward;
- (void)beginSeekingBackward;
- (void)endSeeking;
@end

__attribute__((visibility("default"))) extern NSString *const MPMediaPlaybackIsPreparedToPlayDidChangeNotification API_DEPRECATED("No longer supported.", ios(3.2, 9.0));

#ifdef __cplusplus
}
#endif
