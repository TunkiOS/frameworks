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

/// What to play. The subclasses are the kinds.
API_AVAILABLE(ios(10.1), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerQueueDescriptor : NSObject
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

/// Things from the library to play.
API_AVAILABLE(ios(10.1)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMusicPlayerMediaItemQueueDescriptor : MPMusicPlayerQueueDescriptor
/// What a query finds.
- (nonnull instancetype)initWithQuery:(nonnull MPMediaQuery *)query;
/// A collection.
- (nonnull instancetype)initWithItemCollection:(nonnull MPMediaItemCollection *)itemCollection;
/// The query.
@property (readonly, copy, nonatomic) MPMediaQuery * _Nonnull query;
/// The collection.
@property (readonly, nonatomic, strong) MPMediaItemCollection * _Nonnull itemCollection;
/// What to start with.
@property (nonatomic, strong, nullable) MPMediaItem *startItem;
/// Where to start one of them, in seconds.
- (void)setStartTime:(NSTimeInterval)startTime forItem:(nonnull MPMediaItem *)mediaItem;
/// Where to end one of them, in seconds.
- (void)setEndTime:(NSTimeInterval)endTime forItem:(nonnull MPMediaItem *)mediaItem;
@end

/// Things from the store to play.
API_AVAILABLE(ios(10.1), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerStoreQueueDescriptor : MPMusicPlayerQueueDescriptor
/// Things by their numbers in the store.
- (nonnull instancetype)initWithStoreIDs:(nonnull NSArray<NSString *> *)storeIDs;
/// Their numbers in the store.
@property (copy, nonatomic, nullable) NSArray<NSString *> *storeIDs;
/// What to start with.
@property (copy, nonatomic, nullable) NSString *startItemID;
/// Where to start one of them, in seconds.
- (void)setStartTime:(NSTimeInterval)startTime forItemWithStoreID:(nonnull NSString *)storeID;
/// Where to end one of them, in seconds.
- (void)setEndTime:(NSTimeInterval)endTime forItemWithStoreID:(nonnull NSString *)storeID;
@end

/// What Apple Music's service says about how to play something.
API_AVAILABLE(ios(11.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerPlayParameters : NSObject
/// Takes what the service has sent, or returns nil if it isn't valid.
- (nullable instancetype)initWithDictionary:(nonnull NSDictionary<NSString *,id> *)dictionary;
/// What the service has sent.
@property (readonly, copy, nonatomic) NSDictionary<NSString *,id> * _Nonnull dictionary;
@end

/// Things from Apple Music's service to play.
API_AVAILABLE(ios(11.0), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerPlayParametersQueueDescriptor : MPMusicPlayerQueueDescriptor
/// Several things.
- (nonnull instancetype)initWithPlayParametersQueue:(nonnull NSArray<MPMusicPlayerPlayParameters *> *)playParametersQueue;
/// The things.
@property (copy, nonatomic) NSArray<MPMusicPlayerPlayParameters *> * _Nonnull playParametersQueue;
/// What to start with.
@property (nonatomic, strong, nullable) MPMusicPlayerPlayParameters *startItemPlayParameters;
/// Where to start one of them, in seconds.
- (void)setStartTime:(NSTimeInterval)startTime forItemWithPlayParameters:(nonnull MPMusicPlayerPlayParameters *)playParameters;
/// Where to end one of them, in seconds.
- (void)setEndTime:(NSTimeInterval)endTime forItemWithPlayParameters:(nonnull MPMusicPlayerPlayParameters *)playParameters;
@end

#ifdef __cplusplus
}
#endif
