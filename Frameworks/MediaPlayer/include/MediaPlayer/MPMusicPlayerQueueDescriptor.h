#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

@class MPMediaItem;
@class MPMediaItemCollection;
@class MPMediaQuery;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.1), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerQueueDescriptor : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(ios(10.1)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMusicPlayerMediaItemQueueDescriptor : MPMusicPlayerQueueDescriptor
- (nonnull instancetype)initWithQuery:(nonnull MPMediaQuery *)query;
- (nonnull instancetype)initWithItemCollection:(nonnull MPMediaItemCollection *)itemCollection;
@property (readonly, copy, nonatomic) MPMediaQuery * _Nonnull query;
@property (readonly, nonatomic, strong) MPMediaItemCollection * _Nonnull itemCollection;
@property (nonatomic, strong, nullable) MPMediaItem *startItem;
- (void)setStartTime:(NSTimeInterval)startTime forItem:(nonnull MPMediaItem *)mediaItem;
- (void)setEndTime:(NSTimeInterval)endTime forItem:(nonnull MPMediaItem *)mediaItem;
@end

API_AVAILABLE(ios(10.1), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerStoreQueueDescriptor : MPMusicPlayerQueueDescriptor
- (nonnull instancetype)initWithStoreIDs:(nonnull NSArray<NSString *> *)storeIDs;
@property (copy, nonatomic, nullable) NSArray<NSString *> *storeIDs;
@property (copy, nonatomic, nullable) NSString *startItemID;
- (void)setStartTime:(NSTimeInterval)startTime forItemWithStoreID:(nonnull NSString *)storeID;
- (void)setEndTime:(NSTimeInterval)endTime forItemWithStoreID:(nonnull NSString *)storeID;
@end

API_AVAILABLE(ios(11.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerPlayParameters : NSObject
- (nullable instancetype)initWithDictionary:(nonnull NSDictionary<NSString *,id> *)dictionary;
@property (readonly, copy, nonatomic) NSDictionary<NSString *,id> * _Nonnull dictionary;
@end

API_AVAILABLE(ios(11.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerPlayParametersQueueDescriptor : MPMusicPlayerQueueDescriptor
- (nonnull instancetype)initWithPlayParametersQueue:(nonnull NSArray<MPMusicPlayerPlayParameters *> *)playParametersQueue;
@property (copy, nonatomic) NSArray<MPMusicPlayerPlayParameters *> * _Nonnull playParametersQueue;
@property (nonatomic, strong, nullable) MPMusicPlayerPlayParameters *startItemPlayParameters;
- (void)setStartTime:(NSTimeInterval)startTime forItemWithPlayParameters:(nonnull MPMusicPlayerPlayParameters *)playParameters;
- (void)setEndTime:(NSTimeInterval)endTime forItemWithPlayParameters:(nonnull MPMusicPlayerPlayParameters *)playParameters;
@end

#ifdef __cplusplus
}
#endif
