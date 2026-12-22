#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(8.4, 14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPPlayableContentManagerContext : NSObject
@property (readonly, nonatomic) NSInteger enforcedContentItemsCount;
@property (readonly, nonatomic) NSInteger enforcedContentTreeDepth;
@property (readonly, nonatomic) BOOL contentLimitsEnforced;
@property (readonly, nonatomic) BOOL contentLimitsEnabled API_DEPRECATED("No longer supported.", ios(8.4, 9.0));
@property (readonly, nonatomic) BOOL endpointAvailable;
@end

#ifdef __cplusplus
}
#endif
