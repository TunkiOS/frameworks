#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPMediaItemCollection.h>

@class MPMediaItem;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPMediaPlaylistAttribute : NSUInteger;
typedef enum MPMediaPlaylistAttribute MPMediaPlaylistAttribute;

/// How a playlist was made.
enum API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos) MPMediaPlaylistAttribute : NSUInteger {
    /// By the user.
    MPMediaPlaylistAttributeNone = 0,
    /// By the user on a device.
    MPMediaPlaylistAttributeOnTheGo = (1 << 0),
    /// By rules.
    MPMediaPlaylistAttributeSmart = (1 << 1),
    /// By the system, from a song.
    MPMediaPlaylistAttributeGenius = (1 << 2)
};
@class MPMediaPlaylist;
/// Stands for the number of a playlist.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyPersistentID;
/// Stands for the number of a playlist in Apple Music.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyCloudGlobalID API_AVAILABLE(ios(9.0));
/// Stands for the name of a playlist.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyName;
/// Stands for how a playlist was made.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyPlaylistAttributes;
/// Stands for what a Genius playlist was made from.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertySeedItems;
/// Stands for what a playlist is about.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyDescriptionText API_AVAILABLE(ios(9.3));
/// Stands for who made a playlist.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyAuthorDisplayName API_AVAILABLE(ios(9.3));

/// A playlist in the library.
API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaPlaylist : MPMediaItemCollection
/// Its number, which it keeps.
@property (readonly, nonatomic) MPMediaEntityPersistentID persistentID API_AVAILABLE(ios(7.0));
/// Its number in Apple Music.
@property (readonly, nonatomic, nullable) NSString *cloudGlobalID API_AVAILABLE(ios(14.0));
/// Its name.
@property (readonly, nonatomic, nullable) NSString *name API_AVAILABLE(ios(7.0));
/// How it was made.
@property (readonly, nonatomic) MPMediaPlaylistAttribute playlistAttributes API_AVAILABLE(ios(7.0));
/// What it was made from, if the system made it.
@property (readonly, nonatomic, nullable) NSArray<MPMediaItem *> *seedItems API_AVAILABLE(ios(8.0));
/// What it is about.
@property (readonly, nonatomic, nullable) NSString *descriptionText API_AVAILABLE(ios(9.3));
/// Who made it.
@property (readonly, nonatomic, nullable) NSString *authorDisplayName API_AVAILABLE(ios(9.3));
/// Adds something from the store.
- (void)addItemWithProductID:(nonnull NSString *)productID completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(9.3)) __attribute__((visibility("default"))) API_UNAVAILABLE(macos);
/// Adds things from the library.
- (void)addMediaItems:(nonnull NSArray<MPMediaItem *> *)mediaItems completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(9.3)) __attribute__((visibility("default"))) API_UNAVAILABLE(macos);
@end

/// How to make a playlist.
API_AVAILABLE(ios(9.3)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaPlaylistCreationMetadata : NSObject
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one with a name.
- (nonnull instancetype)initWithName:(nonnull NSString *)name __attribute__((objc_designated_initializer));
/// The name.
@property (readonly, copy, nonatomic) NSString * _Nonnull name;
/// Who makes it. It is the program's name unless this is set.
@property (copy, nonatomic, null_resettable) NSString *authorDisplayName;
/// What it is about.
@property (copy, nonatomic) NSString * _Nonnull descriptionText;
@end

#ifdef __cplusplus
}
#endif
