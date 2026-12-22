#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPMediaEntity.h>

@class MPMediaItemArtwork;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPMediaType : NSUInteger;
typedef enum MPMediaType MPMediaType;

enum API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) MPMediaType : NSUInteger {
    MPMediaTypeMusic = 1 << 0,
    MPMediaTypePodcast = 1 << 1,
    MPMediaTypeAudioBook = 1 << 2,
    MPMediaTypeAudioITunesU API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 3,
    MPMediaTypeAnyAudio = 255,
    MPMediaTypeMovie API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 8,
    MPMediaTypeTVShow API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 9,
    MPMediaTypeVideoPodcast API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 10,
    MPMediaTypeMusicVideo API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 11,
    MPMediaTypeVideoITunesU API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 12,
    MPMediaTypeHomeVideo API_AVAILABLE(ios(7.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 13,
    MPMediaTypeAnyVideo API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 65280,
    MPMediaTypeAny = ~0UL
};
@class MPMediaItem;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyMediaType API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyTitle API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumTitle API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyArtist API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyArtistPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumArtist API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumArtistPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyGenre API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyGenrePersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyComposer API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyComposerPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPlaybackDuration API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumTrackNumber API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumTrackCount API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyDiscNumber API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyDiscCount API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyArtwork API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.13.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyIsExplicit API_AVAILABLE(ios(7.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyLyrics API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyIsCompilation API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyReleaseDate API_AVAILABLE(ios(4.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyBeatsPerMinute API_AVAILABLE(ios(4.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyComments API_AVAILABLE(ios(4.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAssetURL API_AVAILABLE(ios(4.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyIsCloudItem API_AVAILABLE(ios(6.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyHasProtectedAsset API_AVAILABLE(ios(9.2), tvos(9.2), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPodcastTitle API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPodcastPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPlayCount API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertySkipCount API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyRating API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyLastPlayedDate API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyUserGrouping API_AVAILABLE(ios(4.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyBookmarkTime API_AVAILABLE(ios(6.0), tvos(9.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyDateAdded API_AVAILABLE(ios(10.0), tvos(10.0), watchos(5.0), macos(10.12.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPlaybackStoreID API_AVAILABLE(ios(10.3), tvos(10.3), watchos(5.0), macos(10.13));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyIsPreorder API_AVAILABLE(ios(14.5), tvos(14.5), watchos(7.3), macos(11.3));

API_AVAILABLE(ios(3.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMediaItem : MPMediaEntity
@property (readonly, nonatomic) MPMediaEntityPersistentID persistentID API_AVAILABLE(ios(5.0));
@property (readonly, nonatomic) MPMediaType mediaType API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic, nullable) NSString *title API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic, nullable) NSString *albumTitle API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) MPMediaEntityPersistentID albumPersistentID API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic, nullable) NSString *artist API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) MPMediaEntityPersistentID artistPersistentID API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic, nullable) NSString *albumArtist API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) MPMediaEntityPersistentID albumArtistPersistentID API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic, nullable) NSString *genre API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) MPMediaEntityPersistentID genrePersistentID API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic, nullable) NSString *composer API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) MPMediaEntityPersistentID composerPersistentID API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic) NSTimeInterval playbackDuration API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) NSUInteger albumTrackNumber API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) NSUInteger albumTrackCount API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic) NSUInteger discNumber API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) NSUInteger discCount API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic, nullable) MPMediaItemArtwork *artwork API_AVAILABLE(ios(7.0));
@property (readonly, getter=isExplicitItem, nonatomic) BOOL explicitItem API_AVAILABLE(ios(10.0));
@property (readonly, nonatomic, nullable) NSString *lyrics API_AVAILABLE(ios(8.0));
@property (readonly, getter=isCompilation, nonatomic) BOOL compilation API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic, nullable) NSDate *releaseDate API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) NSUInteger beatsPerMinute API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic, nullable) NSString *comments API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic, nullable) NSURL *assetURL API_AVAILABLE(ios(8.0));
@property (readonly, getter=isCloudItem, nonatomic) BOOL cloudItem API_AVAILABLE(ios(8.0));
@property (readonly, getter=hasProtectedAsset, nonatomic) BOOL protectedAsset API_AVAILABLE(ios(9.2));
@property (readonly, nonatomic, nullable) NSString *podcastTitle API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) MPMediaEntityPersistentID podcastPersistentID API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic) NSUInteger playCount API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) NSUInteger skipCount API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) NSUInteger rating API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic, nullable) NSDate *lastPlayedDate API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic, nullable) NSString *userGrouping API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic) NSTimeInterval bookmarkTime API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) NSDate * _Nonnull dateAdded API_AVAILABLE(ios(10.0));
@property (readonly, nonatomic) NSString * _Nonnull playbackStoreID API_AVAILABLE(ios(10.3));
@property (readonly, getter=isPreorder, nonatomic) BOOL preorder API_AVAILABLE(ios(10.3));
@end

#if TARGET_OS_OSX
@class NSImage;
#else
@class UIImage;
#endif

API_AVAILABLE(ios(3.0), tvos(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPMediaItemArtwork : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
#if TARGET_OS_OSX
- (nonnull instancetype)initWithBoundsSize:(CGSize)boundsSize requestHandler:(nonnull NSImage * _Nonnull (^)(CGSize))requestHandler API_AVAILABLE(macos(10.12.2)) __attribute__((visibility("default"))) __attribute__((objc_designated_initializer));
- (nullable NSImage *)imageWithSize:(CGSize)size API_AVAILABLE(macos(10.12.2)) __attribute__((visibility("default")));
#else
- (nonnull instancetype)initWithBoundsSize:(CGSize)boundsSize requestHandler:(nonnull UIImage * _Nonnull (^)(CGSize))requestHandler API_AVAILABLE(ios(10.0), tvos(10.0)) __attribute__((visibility("default"))) __attribute__((objc_designated_initializer));
- (nullable UIImage *)imageWithSize:(CGSize)size API_AVAILABLE(ios(10.0), tvos(10.0)) __attribute__((visibility("default")));
#endif
@property (readonly, nonatomic) CGRect bounds;
@property (readonly, nonatomic) CGRect imageCropRect API_DEPRECATED("No longer supported.", ios(3.0, 10.0));
@end

__attribute__((objc_subclassing_restricted)) API_AVAILABLE(ios(26.0), tvos(26.0), macos(26.0), watchos(26.0), visionos(26.0)) __attribute__((visibility("default")))
@interface MPMediaItemAnimatedArtwork : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
#if TARGET_OS_OSX
- (nonnull instancetype)initWithArtworkID:(nonnull NSString *)artworkID previewImageRequestHandler:(nonnull void (^)(CGSize, void (^ _Nonnull)(NSImage * _Nullable)))previewImageRequestHandler videoAssetFileURLRequestHandler:(nonnull void (^)(CGSize, void (^ _Nonnull)(NSURL * _Nullable)))videoAssetFileURLRequestHandler API_AVAILABLE(macos(26.0)) __attribute__((visibility("default"))) __attribute__((objc_designated_initializer));
#else
- (nonnull instancetype)initWithArtworkID:(nonnull NSString *)artworkID previewImageRequestHandler:(nonnull void (^)(CGSize, void (^ _Nonnull)(UIImage * _Nullable)))previewImageRequestHandler videoAssetFileURLRequestHandler:(nonnull void (^)(CGSize, void (^ _Nonnull)(NSURL * _Nullable)))videoAssetFileURLRequestHandler API_AVAILABLE(ios(26.0), tvos(26.0)) __attribute__((visibility("default"))) __attribute__((objc_designated_initializer));
#endif
@end

#ifdef __cplusplus
}
#endif
