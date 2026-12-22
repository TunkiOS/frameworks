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

/// What a player does.
enum API_AVAILABLE(ios(3.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos) MPMusicPlaybackState : NSInteger {
    /// It has stopped.
    MPMusicPlaybackStateStopped,
    /// It plays.
    MPMusicPlaybackStatePlaying,
    /// It has stopped for now.
    MPMusicPlaybackStatePaused,
    /// The system has stopped it.
    MPMusicPlaybackStateInterrupted,
    /// It goes forward fast.
    MPMusicPlaybackStateSeekingForward,
    /// It goes backward fast.
    MPMusicPlaybackStateSeekingBackward
};
enum __attribute__((enum_extensibility(open))) MPMusicRepeatMode : NSInteger;
typedef enum MPMusicRepeatMode MPMusicRepeatMode;

/// What is played again.
enum API_AVAILABLE(ios(3.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos) MPMusicRepeatMode : NSInteger {
    /// What the user likes.
    MPMusicRepeatModeDefault,
    /// Nothing.
    MPMusicRepeatModeNone,
    /// The song.
    MPMusicRepeatModeOne,
    /// Everything.
    MPMusicRepeatModeAll
};
enum __attribute__((enum_extensibility(open))) MPMusicShuffleMode : NSInteger;
typedef enum MPMusicShuffleMode MPMusicShuffleMode;

/// What is played in a random order.
enum API_AVAILABLE(ios(3.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos) MPMusicShuffleMode : NSInteger {
    /// What the user likes.
    MPMusicShuffleModeDefault,
    /// Nothing.
    MPMusicShuffleModeOff,
    /// Songs.
    MPMusicShuffleModeSongs,
    /// Albums, each in its own order.
    MPMusicShuffleModeAlbums
};

/// Lets the Music program play.
@protocol MPSystemMusicPlayerController <NSObject>
/// Opens the Music program and plays songs there.
- (void)openToPlayQueueDescriptor:(nonnull MPMusicPlayerQueueDescriptor *)queueDescriptor API_AVAILABLE(ios(11.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos) __attribute__((swift_name("openToPlay(_:)")));
@end

/// Plays songs.
API_AVAILABLE(ios(3.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerController : NSObject <MPMediaPlayback>
/// A player for this program.
@property (readonly, nonatomic, class) MPMusicPlayerController * _Nonnull applicationMusicPlayer;
/// A player for this program whose queue can be changed.
@property (readonly, nonatomic, class) MPMusicPlayerApplicationController * _Nonnull applicationQueuePlayer API_AVAILABLE(ios(10.3), tvos(14.0));
/// The Music program's player.
@property (readonly, nonatomic, class) MPMusicPlayerController<MPSystemMusicPlayerController> * _Nonnull systemMusicPlayer;
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// What it does.
@property (readonly, nonatomic) MPMusicPlaybackState playbackState;
/// What is played again.
@property (nonatomic) MPMusicRepeatMode repeatMode;
/// What is played in a random order.
@property (nonatomic) MPMusicShuffleMode shuffleMode;
/// The volume, from 0 to 1.
@property (nonatomic) float volume API_DEPRECATED("No longer supported.", ios(3.0, 7.0)) API_UNAVAILABLE(tvos);
/// What it plays. Setting it plays another song of the queue.
@property (copy, nonatomic, nullable) MPMediaItem *nowPlayingItem;
/// The place of that in the queue.
@property (readonly, nonatomic) NSUInteger indexOfNowPlayingItem API_AVAILABLE(ios(5.0), tvos(14.0));
/// Is going to play what a query finds.
- (void)setQueueWithQuery:(nonnull MPMediaQuery *)query API_UNAVAILABLE(tvos);
/// Is going to play a collection.
- (void)setQueueWithItemCollection:(nonnull MPMediaItemCollection *)itemCollection API_UNAVAILABLE(tvos);
/// Is going to play things from the store.
- (void)setQueueWithStoreIDs:(nonnull NSArray<NSString *> *)storeIDs API_AVAILABLE(ios(9.3), tvos(14.0)) __attribute__((visibility("default")));
/// Is going to play what a descriptor says.
- (void)setQueueWithDescriptor:(nonnull MPMusicPlayerQueueDescriptor *)descriptor API_AVAILABLE(ios(10.1), tvos(14.0)) __attribute__((visibility("default")));
/// Adds songs after the one that plays.
- (void)prependQueueDescriptor:(nonnull MPMusicPlayerQueueDescriptor *)descriptor API_AVAILABLE(ios(10.3), tvos(14.0)) __attribute__((visibility("default")));
/// Adds songs at the end.
- (void)appendQueueDescriptor:(nonnull MPMusicPlayerQueueDescriptor *)descriptor API_AVAILABLE(ios(10.3), tvos(14.0)) __attribute__((visibility("default")));
/// Gets ready to play, and calls a handler.
- (void)prepareToPlayWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(10.1), tvos(14.0)) __attribute__((visibility("default")));
/// Plays the next song.
- (void)skipToNextItem;
/// Plays the song from its start.
- (void)skipToBeginning;
/// Plays the song before.
- (void)skipToPreviousItem;
/// Starts to tell of changes. Each call needs one that ends it.
- (void)beginGeneratingPlaybackNotifications;
/// Stops telling of changes.
- (void)endGeneratingPlaybackNotifications;
/// The older name of the Music program's player.
@property (readonly, nonatomic, class) MPMusicPlayerController *iPodMusicPlayer API_DEPRECATED("No longer supported.", ios(3.0, 8.0)) API_UNAVAILABLE(tvos);
@end

/// A player has started, paused or stopped.
__attribute__((visibility("default"))) extern const NSNotificationName _Nonnull MPMusicPlayerControllerPlaybackStateDidChangeNotification API_AVAILABLE(ios(3.0), tvos(14.0)) API_UNAVAILABLE(watchos, macos);
/// A player plays something else.
__attribute__((visibility("default"))) extern const NSNotificationName _Nonnull MPMusicPlayerControllerNowPlayingItemDidChangeNotification API_AVAILABLE(ios(3.0), tvos(14.0)) API_UNAVAILABLE(watchos, macos);
/// The volume has changed.
__attribute__((visibility("default"))) extern const NSNotificationName _Nonnull MPMusicPlayerControllerVolumeDidChangeNotification API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(tvos, watchos, macos);

#ifdef __cplusplus
}
#endif
