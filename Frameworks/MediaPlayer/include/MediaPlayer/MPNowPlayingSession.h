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

API_AVAILABLE(ios(16.0), tvos(16.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPAdTimeRange : NSObject <NSCopying>
@property (assign, nonatomic) CMTimeRange timeRange API_UNAVAILABLE(macos, watchos);
+ (nonnull instancetype)new __attribute__((unavailable)) API_UNAVAILABLE(watchos, macos);
- (nonnull instancetype)init __attribute__((unavailable)) API_UNAVAILABLE(watchos, macos);
- (nonnull instancetype)initWithTimeRange:(CMTimeRange)timeRange __attribute__((swift_name("init(_:)"))) API_UNAVAILABLE(watchos, macos);
@end

API_AVAILABLE(tvos(14.0), ios(16.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPNowPlayingSession : NSObject
- (nonnull instancetype)initWithPlayers:(nonnull NSArray<AVPlayer *> *)players API_UNAVAILABLE(watchos, macos);
+ (nonnull instancetype)new __attribute__((unavailable)) API_UNAVAILABLE(watchos, macos);
- (nonnull instancetype)init __attribute__((unavailable)) API_UNAVAILABLE(watchos, macos);
@property (readonly, nonatomic, strong) NSArray<AVPlayer *> * _Nonnull players API_UNAVAILABLE(macos, watchos);
@property (nonatomic, weak, nullable) id<MPNowPlayingSessionDelegate> delegate API_UNAVAILABLE(macos, watchos);
@property (assign, nonatomic) BOOL automaticallyPublishesNowPlayingInfo API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(macos, watchos);
@property (readonly, nonatomic, strong) MPNowPlayingInfoCenter * _Nonnull nowPlayingInfoCenter API_UNAVAILABLE(macos, watchos);
@property (readonly, nonatomic, strong) MPRemoteCommandCenter * _Nonnull remoteCommandCenter API_UNAVAILABLE(macos, watchos);
@property (readonly, nonatomic) BOOL canBecomeActive API_UNAVAILABLE(macos, watchos);
@property (readonly, getter=isActive, nonatomic) BOOL active API_UNAVAILABLE(macos, watchos);
- (void)becomeActiveIfPossibleWithCompletion:(void (^ _Nullable)(BOOL))completion API_UNAVAILABLE(watchos, macos);
- (void)addPlayer:(nonnull AVPlayer *)player API_UNAVAILABLE(watchos, macos);
- (void)removePlayer:(nonnull AVPlayer *)player API_UNAVAILABLE(watchos, macos);
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), tvos(14.0)) API_UNAVAILABLE(macos, watchos)
@protocol MPNowPlayingSessionDelegate <NSObject>
@optional
- (void)nowPlayingSessionDidChangeActive:(nonnull MPNowPlayingSession *)nowPlayingSession API_UNAVAILABLE(watchos, macos);
- (void)nowPlayingSessionDidChangeCanBecomeActive:(nonnull MPNowPlayingSession *)nowPlayingSession API_UNAVAILABLE(watchos, macos);
@end

#ifdef __cplusplus
}
#endif
