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

/// What something in the library is.
enum API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) MPMediaType : NSUInteger {
    /// A song.
    MPMediaTypeMusic = 1 << 0,
    /// An episode of a podcast.
    MPMediaTypePodcast = 1 << 1,
    /// An audiobook.
    MPMediaTypeAudioBook = 1 << 2,
    /// A lecture to listen to.
    MPMediaTypeAudioITunesU API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 3,
    /// Anything to listen to.
    MPMediaTypeAnyAudio = 255,
    /// A movie.
    MPMediaTypeMovie API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 8,
    /// An episode of a television series.
    MPMediaTypeTVShow API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 9,
    /// An episode of a podcast to watch.
    MPMediaTypeVideoPodcast API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 10,
    /// A music video.
    MPMediaTypeMusicVideo API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 11,
    /// A lecture to watch.
    MPMediaTypeVideoITunesU API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 12,
    /// A movie of the user's own.
    MPMediaTypeHomeVideo API_AVAILABLE(ios(7.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 1 << 13,
    /// Anything to watch.
    MPMediaTypeAnyVideo API_AVAILABLE(ios(5.0), tvos(9.0), watchos(5.0), macos(10.12.2)) __attribute__((visibility("default"))) = 65280,
    /// Anything.
    MPMediaTypeAny = ~0UL
};
@class MPMediaItem;
/// Stands for the persistent number.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for what it is.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyMediaType API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the title.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyTitle API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the title of the album.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumTitle API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the album persistent number.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for who plays it.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyArtist API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the artist persistent number.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyArtistPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for whose album it is.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumArtist API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the album artist persistent number.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumArtistPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the genre.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyGenre API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the genre persistent number.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyGenrePersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for who wrote it.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyComposer API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the composer persistent number.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyComposerPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for how many seconds it takes.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPlaybackDuration API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for its number on the album.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumTrackNumber API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for how many tracks the album has.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAlbumTrackCount API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the number of the disc.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyDiscNumber API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for how many discs the album has.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyDiscCount API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the image.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyArtwork API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.13.2));
/// Stands for whether it isn't for everyone.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyIsExplicit API_AVAILABLE(ios(7.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the words.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyLyrics API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for whether several people play on the album.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyIsCompilation API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for when it came out.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyReleaseDate API_AVAILABLE(ios(4.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the tempo.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyBeatsPerMinute API_AVAILABLE(ios(4.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for notes about it.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyComments API_AVAILABLE(ios(4.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the URL to play it from.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyAssetURL API_AVAILABLE(ios(4.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for whether it isn't on this device.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyIsCloudItem API_AVAILABLE(ios(6.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for whether only the system can play it.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyHasProtectedAsset API_AVAILABLE(ios(9.2), tvos(9.2), watchos(5.0), macos(10.12.2));
/// Stands for the title of the podcast.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPodcastTitle API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the podcast persistent number.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPodcastPersistentID API_AVAILABLE(ios(4.2), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for how often it was played.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPlayCount API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for how often it was skipped.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertySkipCount API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the user's rating.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyRating API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for when it was last played.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyLastPlayedDate API_AVAILABLE(ios(3.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for the group that the user gave it.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyUserGrouping API_AVAILABLE(ios(4.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for where to go on.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyBookmarkTime API_AVAILABLE(ios(6.0), tvos(9.0), watchos(5.0), macos(10.12.2));
/// Stands for when it came to the library.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyDateAdded API_AVAILABLE(ios(10.0), tvos(10.0), watchos(5.0), macos(10.12.2));
/// Stands for its number in the store.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyPlaybackStoreID API_AVAILABLE(ios(10.3), tvos(10.3), watchos(5.0), macos(10.13));
/// Stands for whether it isn't out yet.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaItemPropertyIsPreorder API_AVAILABLE(ios(14.5), tvos(14.5), watchos(7.3), macos(11.3));

/// A song, episode or movie in the library.
API_AVAILABLE(ios(3.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMediaItem : MPMediaEntity
/// Its number, which it keeps.
@property (readonly, nonatomic) MPMediaEntityPersistentID persistentID API_AVAILABLE(ios(5.0));
/// What it is.
@property (readonly, nonatomic) MPMediaType mediaType API_AVAILABLE(ios(7.0));
/// The title.
@property (readonly, nonatomic, nullable) NSString *title API_AVAILABLE(ios(7.0));
/// The title of the album.
@property (readonly, nonatomic, nullable) NSString *albumTitle API_AVAILABLE(ios(7.0));
/// The number of the album.
@property (readonly, nonatomic) MPMediaEntityPersistentID albumPersistentID API_AVAILABLE(ios(8.0));
/// Who plays it.
@property (readonly, nonatomic, nullable) NSString *artist API_AVAILABLE(ios(7.0));
/// The number of who plays it.
@property (readonly, nonatomic) MPMediaEntityPersistentID artistPersistentID API_AVAILABLE(ios(8.0));
/// Whose album it is.
@property (readonly, nonatomic, nullable) NSString *albumArtist API_AVAILABLE(ios(7.0));
/// The number of whose album it is.
@property (readonly, nonatomic) MPMediaEntityPersistentID albumArtistPersistentID API_AVAILABLE(ios(8.0));
/// The genre.
@property (readonly, nonatomic, nullable) NSString *genre API_AVAILABLE(ios(7.0));
/// The number of the genre.
@property (readonly, nonatomic) MPMediaEntityPersistentID genrePersistentID API_AVAILABLE(ios(8.0));
/// Who wrote it.
@property (readonly, nonatomic, nullable) NSString *composer API_AVAILABLE(ios(7.0));
/// The number of who wrote it.
@property (readonly, nonatomic) MPMediaEntityPersistentID composerPersistentID API_AVAILABLE(ios(8.0));
/// How many seconds it takes.
@property (readonly, nonatomic) NSTimeInterval playbackDuration API_AVAILABLE(ios(7.0));
/// Its number on the album.
@property (readonly, nonatomic) NSUInteger albumTrackNumber API_AVAILABLE(ios(7.0));
/// How many tracks the album has.
@property (readonly, nonatomic) NSUInteger albumTrackCount API_AVAILABLE(ios(8.0));
/// The number of the disc.
@property (readonly, nonatomic) NSUInteger discNumber API_AVAILABLE(ios(7.0));
/// How many discs the album has.
@property (readonly, nonatomic) NSUInteger discCount API_AVAILABLE(ios(8.0));
/// The image.
@property (readonly, nonatomic, nullable) MPMediaItemArtwork *artwork API_AVAILABLE(ios(7.0));
/// Whether it isn't for everyone.
@property (readonly, getter=isExplicitItem, nonatomic) BOOL explicitItem API_AVAILABLE(ios(10.0));
/// The words.
@property (readonly, nonatomic, nullable) NSString *lyrics API_AVAILABLE(ios(8.0));
/// Whether several people play on the album.
@property (readonly, getter=isCompilation, nonatomic) BOOL compilation API_AVAILABLE(ios(8.0));
/// When it came out.
@property (readonly, nonatomic, nullable) NSDate *releaseDate API_AVAILABLE(ios(7.0));
/// The tempo.
@property (readonly, nonatomic) NSUInteger beatsPerMinute API_AVAILABLE(ios(8.0));
/// Notes about it.
@property (readonly, nonatomic, nullable) NSString *comments API_AVAILABLE(ios(8.0));
/// The URL to play it from, or nil if only the system can.
@property (readonly, nonatomic, nullable) NSURL *assetURL API_AVAILABLE(ios(8.0));
/// Whether it isn't on this device.
@property (readonly, getter=isCloudItem, nonatomic) BOOL cloudItem API_AVAILABLE(ios(8.0));
/// Whether only the system can play it.
@property (readonly, getter=hasProtectedAsset, nonatomic) BOOL protectedAsset API_AVAILABLE(ios(9.2));
/// The title of the podcast.
@property (readonly, nonatomic, nullable) NSString *podcastTitle API_AVAILABLE(ios(7.0));
/// The number of the podcast.
@property (readonly, nonatomic) MPMediaEntityPersistentID podcastPersistentID API_AVAILABLE(ios(8.0));
/// How often it was played.
@property (readonly, nonatomic) NSUInteger playCount API_AVAILABLE(ios(7.0));
/// How often it was skipped.
@property (readonly, nonatomic) NSUInteger skipCount API_AVAILABLE(ios(7.0));
/// The user's rating, from 0 to 5.
@property (readonly, nonatomic) NSUInteger rating API_AVAILABLE(ios(7.0));
/// When it was last played.
@property (readonly, nonatomic, nullable) NSDate *lastPlayedDate API_AVAILABLE(ios(7.0));
/// The group that the user gave it.
@property (readonly, nonatomic, nullable) NSString *userGrouping API_AVAILABLE(ios(8.0));
/// Where to go on, in seconds.
@property (readonly, nonatomic) NSTimeInterval bookmarkTime API_AVAILABLE(ios(7.0));
/// When it came to the library.
@property (readonly, nonatomic) NSDate * _Nonnull dateAdded API_AVAILABLE(ios(10.0));
/// Its number in the store.
@property (readonly, nonatomic) NSString * _Nonnull playbackStoreID API_AVAILABLE(ios(10.3));
/// Whether it isn't out yet.
@property (readonly, getter=isPreorder, nonatomic) BOOL preorder API_AVAILABLE(ios(10.3));
@end

#if TARGET_OS_OSX
@class NSImage;
#else
@class UIImage;
#endif

/// The image of something in the library.
API_AVAILABLE(ios(3.0), tvos(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPMediaItemArtwork : NSObject
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
#if TARGET_OS_OSX
/// Makes one whose handler gives the image in the size that is needed.
- (nonnull instancetype)initWithBoundsSize:(CGSize)boundsSize requestHandler:(nonnull NSImage * _Nonnull (^)(CGSize))requestHandler API_AVAILABLE(macos(10.12.2)) __attribute__((visibility("default"))) __attribute__((objc_designated_initializer));
/// The image in a size, or the nearest one there is.
- (nullable NSImage *)imageWithSize:(CGSize)size API_AVAILABLE(macos(10.12.2)) __attribute__((visibility("default")));
#else
/// Makes one whose handler gives the image in the size that is needed.
- (nonnull instancetype)initWithBoundsSize:(CGSize)boundsSize requestHandler:(nonnull UIImage * _Nonnull (^)(CGSize))requestHandler API_AVAILABLE(ios(10.0), tvos(10.0)) __attribute__((visibility("default"))) __attribute__((objc_designated_initializer));
/// The image in a size, or the nearest one there is.
- (nullable UIImage *)imageWithSize:(CGSize)size API_AVAILABLE(ios(10.0), tvos(10.0)) __attribute__((visibility("default")));
#endif
/// The largest size.
@property (readonly, nonatomic) CGRect bounds;
/// The part of the image that counts.
@property (readonly, nonatomic) CGRect imageCropRect API_DEPRECATED("No longer supported.", ios(3.0, 10.0));
@end

/// An image that moves.
__attribute__((objc_subclassing_restricted)) API_AVAILABLE(ios(26.0), tvos(26.0), macos(26.0), watchos(26.0), visionos(26.0)) __attribute__((visibility("default")))
@interface MPMediaItemAnimatedArtwork : NSObject
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
#if TARGET_OS_OSX
/// Makes one whose handlers give a still image and the movie.
- (nonnull instancetype)initWithArtworkID:(nonnull NSString *)artworkID previewImageRequestHandler:(nonnull void (^)(CGSize, void (^ _Nonnull)(NSImage * _Nullable)))previewImageRequestHandler videoAssetFileURLRequestHandler:(nonnull void (^)(CGSize, void (^ _Nonnull)(NSURL * _Nullable)))videoAssetFileURLRequestHandler API_AVAILABLE(macos(26.0)) __attribute__((visibility("default"))) __attribute__((objc_designated_initializer));
#else
/// Makes one whose handlers give a still image and the movie.
- (nonnull instancetype)initWithArtworkID:(nonnull NSString *)artworkID previewImageRequestHandler:(nonnull void (^)(CGSize, void (^ _Nonnull)(UIImage * _Nullable)))previewImageRequestHandler videoAssetFileURLRequestHandler:(nonnull void (^)(CGSize, void (^ _Nonnull)(NSURL * _Nullable)))videoAssetFileURLRequestHandler API_AVAILABLE(ios(26.0), tvos(26.0)) __attribute__((visibility("default"))) __attribute__((objc_designated_initializer));
#endif
@end

#ifdef __cplusplus
}
#endif
