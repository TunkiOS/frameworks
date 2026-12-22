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

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPRemoteCommandCenter : NSObject
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull pauseCommand;
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull playCommand;
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull stopCommand;
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull togglePlayPauseCommand;
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull enableLanguageOptionCommand API_AVAILABLE(ios(9.0), macos(10.12.2));
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull disableLanguageOptionCommand API_AVAILABLE(ios(9.0), macos(10.12.2));
@property (readonly, nonatomic) MPChangePlaybackRateCommand * _Nonnull changePlaybackRateCommand;
@property (readonly, nonatomic) MPChangeRepeatModeCommand * _Nonnull changeRepeatModeCommand;
@property (readonly, nonatomic) MPChangeShuffleModeCommand * _Nonnull changeShuffleModeCommand;
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull nextTrackCommand;
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull previousTrackCommand;
@property (readonly, nonatomic) MPSkipIntervalCommand * _Nonnull skipForwardCommand;
@property (readonly, nonatomic) MPSkipIntervalCommand * _Nonnull skipBackwardCommand;
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull seekForwardCommand;
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull seekBackwardCommand;
@property (readonly, nonatomic) MPChangePlaybackPositionCommand * _Nonnull changePlaybackPositionCommand API_AVAILABLE(ios(9.1), macos(10.12.2));
@property (readonly, nonatomic) MPRatingCommand * _Nonnull ratingCommand;
@property (readonly, nonatomic) MPFeedbackCommand * _Nonnull likeCommand;
@property (readonly, nonatomic) MPFeedbackCommand * _Nonnull dislikeCommand;
@property (readonly, nonatomic) MPFeedbackCommand * _Nonnull bookmarkCommand;
+ (nonnull MPRemoteCommandCenter *)sharedCommandCenter;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
