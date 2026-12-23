#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPNowPlayingInfoMediaType : NSUInteger;
typedef enum MPNowPlayingInfoMediaType MPNowPlayingInfoMediaType;

/// Whether something is to listen to or to watch.
enum API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPNowPlayingInfoMediaType : NSUInteger {
    /// It isn't known.
    MPNowPlayingInfoMediaTypeNone = 0,
    /// To listen to.
    MPNowPlayingInfoMediaTypeAudio,
    /// To watch.
    MPNowPlayingInfoMediaTypeVideo
};
enum __attribute__((enum_extensibility(open))) MPNowPlayingPlaybackState : NSUInteger;
typedef enum MPNowPlayingPlaybackState MPNowPlayingPlaybackState;

/// What the program does.
enum API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPNowPlayingPlaybackState : NSUInteger {
    /// It isn't known.
    MPNowPlayingPlaybackStateUnknown = 0,
    /// It plays.
    MPNowPlayingPlaybackStatePlaying,
    /// It has stopped for now.
    MPNowPlayingPlaybackStatePaused,
    /// It has stopped.
    MPNowPlayingPlaybackStateStopped,
    /// The system has stopped it.
    MPNowPlayingPlaybackStateInterrupted
};

/// Tells the system what the program plays, for its controls.
API_AVAILABLE(ios(5.0), tvos(5.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPNowPlayingInfoCenter : NSObject
/// The program's center.
+ (nonnull MPNowPlayingInfoCenter *)defaultCenter;
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// What it plays, by the names above, or nil for nothing.
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *nowPlayingInfo;
/// What the program does. Only macOS needs it.
@property (nonatomic) MPNowPlayingPlaybackState playbackState API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.12.2));
/// The names of the moving images that the system can show.
@property (readonly, nonatomic, class) NSArray<NSString *> * _Nonnull supportedAnimatedArtworkKeys API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

/// How many seconds were played. The system counts on from there.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyElapsedPlaybackTime API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
/// How fast it plays, where 1 is as usual and 0 is paused.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyPlaybackRate API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
/// How fast it plays when it isn't paused.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyDefaultPlaybackRate API_AVAILABLE(ios(8.0), macos(10.12.2), watchos(5.0));
/// Its place among what is played, from 0.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyPlaybackQueueIndex API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
/// How many things are played.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyPlaybackQueueCount API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
/// The number of the chapter, from 0.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyChapterNumber API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
/// How many chapters there are.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyChapterCount API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
/// Whether it is happening right now.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyIsLiveStream API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0));
/// The languages that there are.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyAvailableLanguageOptions API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
/// The languages that are used.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyCurrentLanguageOptions API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
/// What it is a part of.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoCollectionIdentifier API_AVAILABLE(ios(9.3), macos(10.12.2), watchos(5.0));
/// What the program knows it by.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyExternalContentIdentifier API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0));
/// What the program knows the user by.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyExternalUserProfileIdentifier API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0));
/// The service that it comes from.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyServiceIdentifier API_AVAILABLE(ios(11.0), macos(10.13), watchos(5.0));
/// How much of it was played, from 0 to 1.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyPlaybackProgress API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0));
/// Whether it is something to listen to or to watch.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyMediaType API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0));
/// The URL it is played from.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyAssetURL API_AVAILABLE(ios(10.3), macos(10.12.3), watchos(5.0));
/// The date that belongs to what is played now.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyCurrentPlaybackDate API_AVAILABLE(ios(11.1), macos(10.13.1), watchos(5.0));
/// Where there are ads.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyAdTimeRanges API_AVAILABLE(ios(16.0), tvos(16.0), macos(13.0));
/// Where the credits start, in seconds.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyCreditsStartTime API_AVAILABLE(ios(16.0), tvos(16.0), macos(13.0));
/// The ISRC of the recording.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyInternationalStandardRecordingCode API_AVAILABLE(ios(18.0), tvos(18.0), macos(15.0));
/// Whether the system doesn't suggest it later.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyExcludeFromSuggestions API_AVAILABLE(ios(18.0), tvos(18.0), macos(15.0));
/// A square image that moves.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoProperty1x1AnimatedArtwork API_AVAILABLE(ios(26.0), tvos(26.0), macos(26.0), watchos(26.0), visionos(26.0));
/// An upright image that moves.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoProperty3x4AnimatedArtwork API_AVAILABLE(ios(26.0), tvos(26.0), macos(26.0), watchos(26.0), visionos(26.0));
/// What the program's intents know it by.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyAppEntityIdentifiers API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0));

#ifdef __cplusplus
}
#endif
