#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPPlayableContentDataSource.h>
#import <MediaPlayer/MPPlayableContentDelegate.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(7.1, 14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, macos, watchos)
@interface MPPlayableContentManager : NSObject
@property (nonatomic, weak, nullable) id<MPPlayableContentDataSource> dataSource;
@property (nonatomic, weak, nullable) id<MPPlayableContentDelegate> delegate;
@property (readonly, nonatomic) MPPlayableContentManagerContext * _Nonnull context API_DEPRECATED("No longer supported.", ios(8.4, 14.0));
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull nowPlayingIdentifiers API_DEPRECATED("No longer supported.", ios(10.0, 14.0));
+ (nonnull instancetype)sharedContentManager;
- (void)reloadData;
- (void)beginUpdates;
- (void)endUpdates;
@end

#ifdef __cplusplus
}
#endif
