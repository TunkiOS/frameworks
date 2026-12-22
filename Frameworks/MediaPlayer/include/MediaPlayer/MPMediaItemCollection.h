#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPMediaEntity.h>
#import <MediaPlayer/MPMediaItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaItemCollection : MPMediaEntity
+ (nonnull MPMediaItemCollection *)collectionWithItems:(nonnull NSArray<MPMediaItem *> *)items;
- (nonnull instancetype)initWithItems:(nonnull NSArray<MPMediaItem *> *)items __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) NSArray<MPMediaItem *> * _Nonnull items;
@property (readonly, nonatomic, nullable) MPMediaItem *representativeItem;
@property (readonly, nonatomic) NSUInteger count;
@property (readonly, nonatomic) MPMediaType mediaTypes;
@end

#ifdef __cplusplus
}
#endif
