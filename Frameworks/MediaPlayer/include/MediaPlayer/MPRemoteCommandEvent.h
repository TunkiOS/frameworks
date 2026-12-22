#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPNowPlayingInfoLanguageOption.h>
#import <MediaPlayer/MPRemoteControlTypes.h>

@class MPRemoteCommand;

#ifdef __cplusplus
extern "C" {
#endif

/// The user has done something with the system's controls.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPRemoteCommandEvent : NSObject
/// What it was.
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull command;
/// When, in seconds since the device was started.
@property (readonly, nonatomic) NSTimeInterval timestamp;
@end

/// They want to go some seconds.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPSkipIntervalCommandEvent : MPRemoteCommandEvent
/// How many.
@property (readonly, nonatomic) NSTimeInterval interval;
@end

enum __attribute__((enum_extensibility(open))) MPSeekCommandEventType : NSUInteger;
typedef enum MPSeekCommandEventType MPSeekCommandEventType;

/// Whether going fast starts or ends.
enum API_AVAILABLE(ios(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPSeekCommandEventType : NSUInteger {
    /// It starts.
    MPSeekCommandEventTypeBeginSeeking,
    /// It ends.
    MPSeekCommandEventTypeEndSeeking
};

/// They want to go fast, or no longer.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPSeekCommandEvent : MPRemoteCommandEvent
/// Which of these.
@property (readonly, nonatomic) MPSeekCommandEventType type;
@end

/// They have rated it.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPRatingCommandEvent : MPRemoteCommandEvent
/// The rating.
@property (readonly, nonatomic) float rating;
@end

/// They want to play faster or slower.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangePlaybackRateCommandEvent : MPRemoteCommandEvent
/// How fast.
@property (readonly, nonatomic) float playbackRate;
@end

/// They have said what they think.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPFeedbackCommandEvent : MPRemoteCommandEvent
/// Whether they take it back.
@property (readonly, getter=isNegative, nonatomic) BOOL negative;
@end

/// They want another language.
API_AVAILABLE(ios(9.0), tvos(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangeLanguageOptionCommandEvent : MPRemoteCommandEvent
/// Which one.
@property (readonly, nonatomic) MPNowPlayingInfoLanguageOption * _Nonnull languageOption;
/// For how long.
@property (readonly, nonatomic) MPChangeLanguageOptionSetting setting;
@end

/// They want to go to another place.
API_AVAILABLE(ios(8.0), tvos(8.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangePlaybackPositionCommandEvent : MPRemoteCommandEvent
/// Where, in seconds.
@property (readonly, nonatomic) NSTimeInterval positionTime;
@end

/// They want a random order or not.
API_AVAILABLE(ios(8.0), tvos(8.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangeShuffleModeCommandEvent : MPRemoteCommandEvent
/// What is to be in a random order.
@property (readonly, nonatomic) MPShuffleType shuffleType;
/// Whether it stays so next time.
@property (readonly, nonatomic) BOOL preservesShuffleMode;
@end

/// They want to hear it again or not.
API_AVAILABLE(ios(8.0), tvos(8.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangeRepeatModeCommandEvent : MPRemoteCommandEvent
/// What is to be played again.
@property (readonly, nonatomic) MPRepeatType repeatType;
/// Whether it stays so next time.
@property (readonly, nonatomic) BOOL preservesRepeatMode;
@end

#ifdef __cplusplus
}
#endif
