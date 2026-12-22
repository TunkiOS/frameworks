#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPMediaEntity.h>
#import <MediaPlayer/MPMediaItem.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Some songs, episodes or movies.
API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaItemCollection : MPMediaEntity
/// Makes a collection.
+ (nonnull MPMediaItemCollection *)collectionWithItems:(nonnull NSArray<MPMediaItem *> *)items;
/// Makes a collection.
- (nonnull instancetype)initWithItems:(nonnull NSArray<MPMediaItem *> *)items __attribute__((objc_designated_initializer));
/// What is in it.
@property (readonly, nonatomic) NSArray<MPMediaItem *> * _Nonnull items;
/// The one that stands for all, such as for the title of an album.
@property (readonly, nonatomic, nullable) MPMediaItem *representativeItem;
/// How many there are.
@property (readonly, nonatomic) NSUInteger count;
/// What they are.
@property (readonly, nonatomic) MPMediaType mediaTypes;
@end

#ifdef __cplusplus
}
#endif
