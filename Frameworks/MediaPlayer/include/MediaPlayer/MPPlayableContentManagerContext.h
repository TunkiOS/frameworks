#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What a car can show.
API_DEPRECATED("No longer supported.", ios(8.4, 14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPPlayableContentManagerContext : NSObject
/// How many items a list has at most.
@property (readonly, nonatomic) NSInteger enforcedContentItemsCount;
/// How many lists are in each other at most.
@property (readonly, nonatomic) NSInteger enforcedContentTreeDepth;
/// Whether lists are short now, such as while driving.
@property (readonly, nonatomic) BOOL contentLimitsEnforced;
/// Whether lists are ever short.
@property (readonly, nonatomic) BOOL contentLimitsEnabled API_DEPRECATED("No longer supported.", ios(8.4, 9.0));
/// Whether a car is connected.
@property (readonly, nonatomic) BOOL endpointAvailable;
@end

#ifdef __cplusplus
}
#endif
