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

enum API_AVAILABLE(ios(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPRemoteCommandHandlerStatus : NSInteger {
    MPRemoteCommandHandlerStatusSuccess = 0,
    MPRemoteCommandHandlerStatusNoSuchContent = 100,
    MPRemoteCommandHandlerStatusNoActionableNowPlayingItem API_AVAILABLE(ios(9.1), macos(10.12.2)) __attribute__((visibility("default"))) = 110,
    MPRemoteCommandHandlerStatusDeviceNotFound API_AVAILABLE(ios(11.0), macos(10.13)) __attribute__((visibility("default"))) = 120,
    MPRemoteCommandHandlerStatusCommandFailed = 200
};

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPRemoteCommand : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (getter=isEnabled, assign, nonatomic) BOOL enabled;
- (void)addTarget:(nonnull id)target action:(nonnull SEL)action;
- (void)removeTarget:(nonnull id)target action:(nullable SEL)action;
- (void)removeTarget:(nullable id)target;
- (nonnull id)addTargetWithHandler:(nonnull MPRemoteCommandHandlerStatus (^)(MPRemoteCommandEvent * _Nonnull))handler;
@end

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPSkipIntervalCommand : MPRemoteCommand
@property (copy, nonatomic) NSArray<NSNumber *> * _Nonnull preferredIntervals;
@end

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPFeedbackCommand : MPRemoteCommand
@property (getter=isActive, assign, nonatomic) BOOL active;
@property (copy, nonatomic) NSString * _Nonnull localizedTitle;
@property (copy, nonatomic) NSString * _Nonnull localizedShortTitle API_AVAILABLE(ios(8.0));
@end

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPRatingCommand : MPRemoteCommand
@property (assign, nonatomic) float minimumRating;
@property (assign, nonatomic) float maximumRating;
@end

API_AVAILABLE(ios(7.1), tvos(7.1), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangePlaybackRateCommand : MPRemoteCommand
@property (copy, nonatomic) NSArray<NSNumber *> * _Nonnull supportedPlaybackRates;
@end

API_AVAILABLE(ios(9.0), tvos(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangePlaybackPositionCommand : MPRemoteCommand
@end

API_AVAILABLE(ios(8.0), tvos(8.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangeShuffleModeCommand : MPRemoteCommand
@property (assign, nonatomic) MPShuffleType currentShuffleType;
@end

API_AVAILABLE(ios(8.0), tvos(8.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPChangeRepeatModeCommand : MPRemoteCommand
@property (assign, nonatomic) MPRepeatType currentRepeatType;
@end

#ifdef __cplusplus
}
#endif
