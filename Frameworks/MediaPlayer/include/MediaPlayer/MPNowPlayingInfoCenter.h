#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPNowPlayingInfoMediaType : NSUInteger;
typedef enum MPNowPlayingInfoMediaType MPNowPlayingInfoMediaType;

enum API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPNowPlayingInfoMediaType : NSUInteger {
    MPNowPlayingInfoMediaTypeNone = 0,
    MPNowPlayingInfoMediaTypeAudio,
    MPNowPlayingInfoMediaTypeVideo
};
enum __attribute__((enum_extensibility(open))) MPNowPlayingPlaybackState : NSUInteger;
typedef enum MPNowPlayingPlaybackState MPNowPlayingPlaybackState;

enum API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPNowPlayingPlaybackState : NSUInteger {
    MPNowPlayingPlaybackStateUnknown = 0,
    MPNowPlayingPlaybackStatePlaying,
    MPNowPlayingPlaybackStatePaused,
    MPNowPlayingPlaybackStateStopped,
    MPNowPlayingPlaybackStateInterrupted
};

API_AVAILABLE(ios(5.0), tvos(5.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPNowPlayingInfoCenter : NSObject
+ (nonnull MPNowPlayingInfoCenter *)defaultCenter;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *nowPlayingInfo;
@property (nonatomic) MPNowPlayingPlaybackState playbackState API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.12.2));
@property (readonly, nonatomic, class) NSArray<NSString *> * _Nonnull supportedAnimatedArtworkKeys API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyElapsedPlaybackTime API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyPlaybackRate API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyDefaultPlaybackRate API_AVAILABLE(ios(8.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyPlaybackQueueIndex API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyPlaybackQueueCount API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyChapterNumber API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyChapterCount API_AVAILABLE(ios(5.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyIsLiveStream API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyAvailableLanguageOptions API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyCurrentLanguageOptions API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoCollectionIdentifier API_AVAILABLE(ios(9.3), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyExternalContentIdentifier API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyExternalUserProfileIdentifier API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyServiceIdentifier API_AVAILABLE(ios(11.0), macos(10.13), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyPlaybackProgress API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyMediaType API_AVAILABLE(ios(10.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyAssetURL API_AVAILABLE(ios(10.3), macos(10.12.3), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyCurrentPlaybackDate API_AVAILABLE(ios(11.1), macos(10.13.1), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyAdTimeRanges API_AVAILABLE(ios(16.0), tvos(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyCreditsStartTime API_AVAILABLE(ios(16.0), tvos(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyInternationalStandardRecordingCode API_AVAILABLE(ios(18.0), tvos(18.0), macos(15.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyExcludeFromSuggestions API_AVAILABLE(ios(18.0), tvos(18.0), macos(15.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoProperty1x1AnimatedArtwork API_AVAILABLE(ios(26.0), tvos(26.0), macos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoProperty3x4AnimatedArtwork API_AVAILABLE(ios(26.0), tvos(26.0), macos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPNowPlayingInfoPropertyAppEntityIdentifiers API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0));

#ifdef __cplusplus
}
#endif
