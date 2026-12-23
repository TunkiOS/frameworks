#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTimeRange.h>

@class MPNowPlayingInfoCenter;
@class MPRemoteCommandCenter;
@class AVPlayer;
@protocol MPNowPlayingSessionDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// Where there is an ad.
API_AVAILABLE(ios(16.0), tvos(16.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPAdTimeRange : NSObject <NSCopying>
/// From when to when.
@property (assign, nonatomic) CMTimeRange timeRange API_UNAVAILABLE(macos, watchos);
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable)) API_UNAVAILABLE(watchos, macos);
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable)) API_UNAVAILABLE(watchos, macos);
/// Makes one from its times.
- (nonnull instancetype)initWithTimeRange:(CMTimeRange)timeRange __attribute__((swift_name("init(_:)"))) API_UNAVAILABLE(watchos, macos);
@end

/// One of several things that a program plays at once.
API_AVAILABLE(tvos(14.0), ios(16.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPNowPlayingSession : NSObject
/// Makes a session of some players.
- (nonnull instancetype)initWithPlayers:(nonnull NSArray<AVPlayer *> *)players API_UNAVAILABLE(watchos, macos);
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable)) API_UNAVAILABLE(watchos, macos);
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable)) API_UNAVAILABLE(watchos, macos);
/// The players.
@property (readonly, nonatomic, strong) NSArray<AVPlayer *> * _Nonnull players API_UNAVAILABLE(macos, watchos);
/// Follows the session.
@property (nonatomic, weak, nullable) id<MPNowPlayingSessionDelegate> delegate API_UNAVAILABLE(macos, watchos);
/// Whether the system is told by itself what they play.
@property (assign, nonatomic) BOOL automaticallyPublishesNowPlayingInfo API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(macos, watchos);
/// Tells the system what this session plays.
@property (readonly, nonatomic, strong) MPNowPlayingInfoCenter * _Nonnull nowPlayingInfoCenter API_UNAVAILABLE(macos, watchos);
/// The system's controls for this session.
@property (readonly, nonatomic, strong) MPRemoteCommandCenter * _Nonnull remoteCommandCenter API_UNAVAILABLE(macos, watchos);
/// Whether the system's controls could be for this session.
@property (readonly, nonatomic) BOOL canBecomeActive API_UNAVAILABLE(macos, watchos);
/// Whether the system's controls are for this session.
@property (readonly, getter=isActive, nonatomic) BOOL active API_UNAVAILABLE(macos, watchos);
/// Asks for the system's controls. The handler is told whether it got them.
- (void)becomeActiveIfPossibleWithCompletion:(void (^ _Nullable)(BOOL))completion API_UNAVAILABLE(watchos, macos);
/// Adds a player.
- (void)addPlayer:(nonnull AVPlayer *)player API_UNAVAILABLE(watchos, macos);
/// Takes a player out.
- (void)removePlayer:(nonnull AVPlayer *)player API_UNAVAILABLE(watchos, macos);
@end

/// Follows a session.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), tvos(14.0)) API_UNAVAILABLE(macos, watchos)
@protocol MPNowPlayingSessionDelegate <NSObject>
@optional
/// It got the system's controls, or lost them.
- (void)nowPlayingSessionDidChangeActive:(nonnull MPNowPlayingSession *)nowPlayingSession API_UNAVAILABLE(watchos, macos);
/// Whether it could get them has changed.
- (void)nowPlayingSessionDidChangeCanBecomeActive:(nonnull MPNowPlayingSession *)nowPlayingSession API_UNAVAILABLE(watchos, macos);
@end

#ifdef __cplusplus
}
#endif
