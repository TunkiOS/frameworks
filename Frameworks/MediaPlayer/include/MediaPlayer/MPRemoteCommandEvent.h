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

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPRemoteCommandEvent : NSObject
@property (readonly, nonatomic) MPRemoteCommand * _Nonnull command;
@property (readonly, nonatomic) NSTimeInterval timestamp;
@end

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPSkipIntervalCommandEvent : MPRemoteCommandEvent
@property (readonly, nonatomic) NSTimeInterval interval;
@end

enum __attribute__((enum_extensibility(open))) MPSeekCommandEventType : NSUInteger;
typedef enum MPSeekCommandEventType MPSeekCommandEventType;

enum API_AVAILABLE(ios(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPSeekCommandEventType : NSUInteger {
    MPSeekCommandEventTypeBeginSeeking,
    MPSeekCommandEventTypeEndSeeking
};

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPSeekCommandEvent : MPRemoteCommandEvent
@property (readonly, nonatomic) MPSeekCommandEventType type;
@end

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPRatingCommandEvent : MPRemoteCommandEvent
@property (readonly, nonatomic) float rating;
@end

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangePlaybackRateCommandEvent : MPRemoteCommandEvent
@property (readonly, nonatomic) float playbackRate;
@end

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPFeedbackCommandEvent : MPRemoteCommandEvent
@property (readonly, getter=isNegative, nonatomic) BOOL negative;
@end

API_AVAILABLE(ios(9.0), tvos(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangeLanguageOptionCommandEvent : MPRemoteCommandEvent
@property (readonly, nonatomic) MPNowPlayingInfoLanguageOption * _Nonnull languageOption;
@property (readonly, nonatomic) MPChangeLanguageOptionSetting setting;
@end

API_AVAILABLE(ios(8.0), tvos(8.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangePlaybackPositionCommandEvent : MPRemoteCommandEvent
@property (readonly, nonatomic) NSTimeInterval positionTime;
@end

API_AVAILABLE(ios(8.0), tvos(8.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangeShuffleModeCommandEvent : MPRemoteCommandEvent
@property (readonly, nonatomic) MPShuffleType shuffleType;
@property (readonly, nonatomic) BOOL preservesShuffleMode;
@end

API_AVAILABLE(ios(8.0), tvos(8.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangeRepeatModeCommandEvent : MPRemoteCommandEvent
@property (readonly, nonatomic) MPRepeatType repeatType;
@property (readonly, nonatomic) BOOL preservesRepeatMode;
@end

#ifdef __cplusplus
}
#endif
