#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

@class MPChangePlaybackPositionCommand;
@class MPChangePlaybackRateCommand;
@class MPChangeRepeatModeCommand;
@class MPChangeShuffleModeCommand;
@class MPFeedbackCommand;
@class MPRatingCommand;
@class MPRemoteCommand;
@class MPSkipIntervalCommand;

#ifdef __cplusplus
extern "C" {
#endif

/// All that the user can do with the system's controls.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPRemoteCommandCenter : NSObject
/// To stop for now.
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull pauseCommand;
/// To play.
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull playCommand;
/// To stop.
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull stopCommand;
/// To play or stop for now, whichever it doesn't.
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull togglePlayPauseCommand;
/// To use a language.
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull enableLanguageOptionCommand API_AVAILABLE(ios(9.0), macos(10.12.2));
/// To use a language no longer.
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull disableLanguageOptionCommand API_AVAILABLE(ios(9.0), macos(10.12.2));
/// To play faster or slower.
@property (readonly, nonatomic) MPChangePlaybackRateCommand * _Nonnull changePlaybackRateCommand;
/// To play again or not.
@property (readonly, nonatomic) MPChangeRepeatModeCommand * _Nonnull changeRepeatModeCommand;
/// To play in a random order or not.
@property (readonly, nonatomic) MPChangeShuffleModeCommand * _Nonnull changeShuffleModeCommand;
/// To play the next.
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull nextTrackCommand;
/// To play the one before.
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull previousTrackCommand;
/// To go some seconds forward.
@property (readonly, nonatomic) MPSkipIntervalCommand * _Nonnull skipForwardCommand;
/// To go some seconds back.
@property (readonly, nonatomic) MPSkipIntervalCommand * _Nonnull skipBackwardCommand;
/// To go forward fast.
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull seekForwardCommand;
/// To go backward fast.
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull seekBackwardCommand;
/// To go to another place.
@property (readonly, nonatomic) MPChangePlaybackPositionCommand * _Nonnull changePlaybackPositionCommand API_AVAILABLE(ios(9.1), macos(10.12.2));
/// To rate it.
@property (readonly, nonatomic) MPRatingCommand * _Nonnull ratingCommand;
/// To say that they like it.
@property (readonly, nonatomic) MPFeedbackCommand * _Nonnull likeCommand;
/// To say that they don't like it.
@property (readonly, nonatomic) MPFeedbackCommand * _Nonnull dislikeCommand;
/// To mark it for later.
@property (readonly, nonatomic) MPFeedbackCommand * _Nonnull bookmarkCommand;
/// The program's center.
+ (nonnull MPRemoteCommandCenter *)sharedCommandCenter;
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
