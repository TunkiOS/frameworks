#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

@class MPContentItem;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(7.1, 14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol MPPlayableContentDataSource <NSObject>
@optional
- (void)beginLoadingChildItemsAtIndexPath:(nonnull NSIndexPath *)indexPath completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (BOOL)childItemsDisplayPlaybackProgressAtIndexPath:(nonnull NSIndexPath *)indexPath;
- (void)contentItemForIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(MPContentItem * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(10.0, 14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, macos, watchos);
@required
- (NSInteger)numberOfChildItemsAtIndexPath:(nonnull NSIndexPath *)indexPath;
- (nullable MPContentItem *)contentItemAtIndexPath:(nonnull NSIndexPath *)indexPath;
@end

#ifdef __cplusplus
}
#endif
