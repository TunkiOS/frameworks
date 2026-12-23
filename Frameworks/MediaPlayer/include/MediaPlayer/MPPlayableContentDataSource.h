#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

@class MPContentItem;

#ifdef __cplusplus
extern "C" {
#endif

/// Gives a car the program's things to choose from.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(7.1, 14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol MPPlayableContentDataSource <NSObject>
@optional
/// Gets ready what is in an item.
- (void)beginLoadingChildItemsAtIndexPath:(nonnull NSIndexPath *)indexPath completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
/// Whether to show how much of each was played.
- (BOOL)childItemsDisplayPlaybackProgressAtIndexPath:(nonnull NSIndexPath *)indexPath;
/// Finds the item with an identifier.
- (void)contentItemForIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(MPContentItem * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(10.0, 14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, macos, watchos);
@required
/// How many items are in one.
- (NSInteger)numberOfChildItemsAtIndexPath:(nonnull NSIndexPath *)indexPath;
/// The item at a place.
- (nullable MPContentItem *)contentItemAtIndexPath:(nonnull NSIndexPath *)indexPath;
@end

#ifdef __cplusplus
}
#endif
