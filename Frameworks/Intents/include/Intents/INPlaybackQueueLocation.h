#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPlaybackQueueLocation : NSInteger;
typedef enum INPlaybackQueueLocation INPlaybackQueueLocation;

/// When to play something.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INPlaybackQueueLocation : NSInteger {
    /// It isn't known.
    INPlaybackQueueLocationUnknown = 0,
    /// Now.
    INPlaybackQueueLocationNow,
    /// Next.
    INPlaybackQueueLocationNext,
    /// Later.
    INPlaybackQueueLocationLater
};

#ifdef __cplusplus
}
#endif
