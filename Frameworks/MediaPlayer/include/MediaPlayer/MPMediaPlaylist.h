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

enum API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos) MPMediaPlaylistAttribute : NSUInteger {
    MPMediaPlaylistAttributeNone = 0,
    MPMediaPlaylistAttributeOnTheGo = (1 << 0),
    MPMediaPlaylistAttributeSmart = (1 << 1),
    MPMediaPlaylistAttributeGenius = (1 << 2)
};
@class MPMediaPlaylist;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyPersistentID;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyCloudGlobalID API_AVAILABLE(ios(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyName;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyPlaylistAttributes;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertySeedItems;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyDescriptionText API_AVAILABLE(ios(9.3));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMediaPlaylistPropertyAuthorDisplayName API_AVAILABLE(ios(9.3));

API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaPlaylist : MPMediaItemCollection
@property (readonly, nonatomic) MPMediaEntityPersistentID persistentID API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic, nullable) NSString *cloudGlobalID API_AVAILABLE(ios(14.0));
@property (readonly, nonatomic, nullable) NSString *name API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic) MPMediaPlaylistAttribute playlistAttributes API_AVAILABLE(ios(7.0));
@property (readonly, nonatomic, nullable) NSArray<MPMediaItem *> *seedItems API_AVAILABLE(ios(8.0));
@property (readonly, nonatomic, nullable) NSString *descriptionText API_AVAILABLE(ios(9.3));
@property (readonly, nonatomic, nullable) NSString *authorDisplayName API_AVAILABLE(ios(9.3));
- (void)addItemWithProductID:(nonnull NSString *)productID completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(9.3)) __attribute__((visibility("default"))) API_UNAVAILABLE(macos);
- (void)addMediaItems:(nonnull NSArray<MPMediaItem *> *)mediaItems completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(9.3)) __attribute__((visibility("default"))) API_UNAVAILABLE(macos);
@end

API_AVAILABLE(ios(9.3)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaPlaylistCreationMetadata : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithName:(nonnull NSString *)name __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) NSString * _Nonnull name;
@property (copy, nonatomic, null_resettable) NSString *authorDisplayName;
@property (copy, nonatomic) NSString * _Nonnull descriptionText;
@end

#ifdef __cplusplus
}
#endif
