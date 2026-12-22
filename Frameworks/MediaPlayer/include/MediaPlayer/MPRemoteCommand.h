#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPRemoteControlTypes.h>

@class MPRemoteCommandEvent;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPRemoteCommandHandlerStatus : NSInteger;
typedef enum MPRemoteCommandHandlerStatus MPRemoteCommandHandlerStatus;

/// What became of a command.
enum API_AVAILABLE(ios(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPRemoteCommandHandlerStatus : NSInteger {
    /// It was done.
    MPRemoteCommandHandlerStatusSuccess = 0,
    /// There is nothing like that.
    MPRemoteCommandHandlerStatusNoSuchContent = 100,
    /// Nothing plays that it could be about.
    MPRemoteCommandHandlerStatusNoActionableNowPlayingItem API_AVAILABLE(ios(9.1), macos(10.12.2)) __attribute__((visibility("default"))) = 110,
    /// The device for it isn't there.
    MPRemoteCommandHandlerStatusDeviceNotFound API_AVAILABLE(ios(11.0), macos(10.13)) __attribute__((visibility("default"))) = 120,
    /// It couldn't be done.
    MPRemoteCommandHandlerStatusCommandFailed = 200
};

/// Something that the user can do with the system's controls.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPRemoteCommand : NSObject
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Whether they can do it now.
@property (getter=isEnabled, assign, nonatomic) BOOL enabled;
/// Sends a message when they do.
- (void)addTarget:(nonnull id)target action:(nonnull SEL)action;
/// Stops sending a message. Without a selector it stops all of an object's.
- (void)removeTarget:(nonnull id)target action:(nullable SEL)action;
/// Stops all messages to an object, or a handler.
- (void)removeTarget:(nullable id)target;
/// Calls a block when they do, and returns what to remove it with.
- (nonnull id)addTargetWithHandler:(nonnull MPRemoteCommandHandlerStatus (^)(MPRemoteCommandEvent * _Nonnull))handler;
@end

/// To go some seconds forward or back.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPSkipIntervalCommand : MPRemoteCommand
/// How many seconds.
@property (copy, nonatomic) NSArray<NSNumber *> * _Nonnull preferredIntervals;
@end

/// To say what they think of a song.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPFeedbackCommand : MPRemoteCommand
/// Whether they have said it.
@property (getter=isActive, assign, nonatomic) BOOL active;
/// The text for it.
@property (copy, nonatomic) NSString * _Nonnull localizedTitle;
/// A short text for it.
@property (copy, nonatomic) NSString * _Nonnull localizedShortTitle API_AVAILABLE(ios(8.0));
@end

/// To rate a song.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPRatingCommand : MPRemoteCommand
/// The lowest rating.
@property (assign, nonatomic) float minimumRating;
/// The highest rating.
@property (assign, nonatomic) float maximumRating;
@end

/// To play faster or slower.
API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangePlaybackRateCommand : MPRemoteCommand
/// How fast it can play.
@property (copy, nonatomic) NSArray<NSNumber *> * _Nonnull supportedPlaybackRates;
@end

/// To go to another place.
API_AVAILABLE(ios(9.0), tvos(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangePlaybackPositionCommand : MPRemoteCommand
@end

/// To play in a random order or not.
API_AVAILABLE(ios(8.0), tvos(8.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangeShuffleModeCommand : MPRemoteCommand
/// What is in a random order now.
@property (assign, nonatomic) MPShuffleType currentShuffleType;
@end

/// To play again or not.
API_AVAILABLE(ios(8.0), tvos(8.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangeRepeatModeCommand : MPRemoteCommand
/// What is played again now.
@property (assign, nonatomic) MPRepeatType currentRepeatType;
@end

#ifdef __cplusplus
}
#endif
