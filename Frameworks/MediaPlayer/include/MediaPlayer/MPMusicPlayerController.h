#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPMediaItemCollection.h>
#import <MediaPlayer/MPMediaItem.h>
#import <MediaPlayer/MPMediaQuery.h>
#import <MediaPlayer/MPMediaPlayback.h>
#import <MediaPlayer/MPMusicPlayerQueueDescriptor.h>

@class MPMusicPlayerApplicationController;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPMusicPlaybackState : NSInteger;
typedef enum MPMusicPlaybackState MPMusicPlaybackState;

enum API_AVAILABLE(ios(3.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos) MPMusicPlaybackState : NSInteger {
    MPMusicPlaybackStateStopped,
    MPMusicPlaybackStatePlaying,
    MPMusicPlaybackStatePaused,
    MPMusicPlaybackStateInterrupted,
    MPMusicPlaybackStateSeekingForward,
    MPMusicPlaybackStateSeekingBackward
};
enum __attribute__((enum_extensibility(open))) MPMusicRepeatMode : NSInteger;
typedef enum MPMusicRepeatMode MPMusicRepeatMode;

enum API_AVAILABLE(ios(3.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos) MPMusicRepeatMode : NSInteger {
    MPMusicRepeatModeDefault,
    MPMusicRepeatModeNone,
    MPMusicRepeatModeOne,
    MPMusicRepeatModeAll
};
enum __attribute__((enum_extensibility(open))) MPMusicShuffleMode : NSInteger;
typedef enum MPMusicShuffleMode MPMusicShuffleMode;

enum API_AVAILABLE(ios(3.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos) MPMusicShuffleMode : NSInteger {
    MPMusicShuffleModeDefault,
    MPMusicShuffleModeOff,
    MPMusicShuffleModeSongs,
    MPMusicShuffleModeAlbums
};

@protocol MPSystemMusicPlayerController <NSObject>
- (void)openToPlayQueueDescriptor:(nonnull MPMusicPlayerQueueDescriptor *)queueDescriptor API_AVAILABLE(ios(11.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos) __attribute__((swift_name("openToPlay(_:)")));
@end

API_AVAILABLE(ios(3.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerController : NSObject <MPMediaPlayback>
@property (readonly, nonatomic, class) MPMusicPlayerController * _Nonnull applicationMusicPlayer;
@property (readonly, nonatomic, class) MPMusicPlayerApplicationController * _Nonnull applicationQueuePlayer API_AVAILABLE(ios(10.3), tvos(14.0));
@property (readonly, nonatomic, class) MPMusicPlayerController<MPSystemMusicPlayerController> * _Nonnull systemMusicPlayer;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) MPMusicPlaybackState playbackState;
@property (nonatomic) MPMusicRepeatMode repeatMode;
@property (nonatomic) MPMusicShuffleMode shuffleMode;
@property (nonatomic) float volume API_DEPRECATED("No longer supported.", ios(3.0, 7.0)) API_UNAVAILABLE(tvos);
@property (copy, nonatomic, nullable) MPMediaItem *nowPlayingItem;
@property (readonly, nonatomic) NSUInteger indexOfNowPlayingItem API_AVAILABLE(ios(5.0), tvos(14.0));
- (void)setQueueWithQuery:(nonnull MPMediaQuery *)query API_UNAVAILABLE(tvos);
- (void)setQueueWithItemCollection:(nonnull MPMediaItemCollection *)itemCollection API_UNAVAILABLE(tvos);
- (void)setQueueWithStoreIDs:(nonnull NSArray<NSString *> *)storeIDs API_AVAILABLE(ios(9.3), tvos(14.0)) __attribute__((visibility("default")));
- (void)setQueueWithDescriptor:(nonnull MPMusicPlayerQueueDescriptor *)descriptor API_AVAILABLE(ios(10.1), tvos(14.0)) __attribute__((visibility("default")));
- (void)prependQueueDescriptor:(nonnull MPMusicPlayerQueueDescriptor *)descriptor API_AVAILABLE(ios(10.3), tvos(14.0)) __attribute__((visibility("default")));
- (void)appendQueueDescriptor:(nonnull MPMusicPlayerQueueDescriptor *)descriptor API_AVAILABLE(ios(10.3), tvos(14.0)) __attribute__((visibility("default")));
- (void)prepareToPlayWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(10.1), tvos(14.0)) __attribute__((visibility("default")));
- (void)skipToNextItem;
- (void)skipToBeginning;
- (void)skipToPreviousItem;
- (void)beginGeneratingPlaybackNotifications;
- (void)endGeneratingPlaybackNotifications;
@property (readonly, nonatomic, class) MPMusicPlayerController *iPodMusicPlayer API_DEPRECATED("No longer supported.", ios(3.0, 8.0)) API_UNAVAILABLE(tvos);
@end

__attribute__((visibility("default"))) extern const NSNotificationName _Nonnull MPMusicPlayerControllerPlaybackStateDidChangeNotification API_AVAILABLE(ios(3.0), tvos(14.0)) API_UNAVAILABLE(watchos, macos);
__attribute__((visibility("default"))) extern const NSNotificationName _Nonnull MPMusicPlayerControllerNowPlayingItemDidChangeNotification API_AVAILABLE(ios(3.0), tvos(14.0)) API_UNAVAILABLE(watchos, macos);
__attribute__((visibility("default"))) extern const NSNotificationName _Nonnull MPMusicPlayerControllerVolumeDidChangeNotification API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(tvos, watchos, macos);

#ifdef __cplusplus
}
#endif
