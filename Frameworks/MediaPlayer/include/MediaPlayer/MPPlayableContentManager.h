#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPPlayableContentDataSource.h>
#import <MediaPlayer/MPPlayableContentDelegate.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Shows the program's things in a car.
API_DEPRECATED("No longer supported.", ios(7.1, 14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, macos, watchos)
@interface MPPlayableContentManager : NSObject
/// What gives the items.
@property (nonatomic, weak, nullable) id<MPPlayableContentDataSource> dataSource;
/// What is told when one is chosen.
@property (nonatomic, weak, nullable) id<MPPlayableContentDelegate> delegate;
/// What the car can show.
@property (readonly, nonatomic) MPPlayableContentManagerContext * _Nonnull context API_DEPRECATED("No longer supported.", ios(8.4, 14.0));
/// The items that play now.
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull nowPlayingIdentifiers API_DEPRECATED("No longer supported.", ios(10.0, 14.0));
/// The program's manager.
+ (nonnull instancetype)sharedContentManager;
/// Asks the data source for everything again.
- (void)reloadData;
/// Waits with showing changes to items.
- (void)beginUpdates;
/// Shows all changes to items.
- (void)endUpdates;
@end

#ifdef __cplusplus
}
#endif
