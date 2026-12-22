#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPlaybackRepeatMode : NSInteger;
typedef enum INPlaybackRepeatMode INPlaybackRepeatMode;

/// What to play again and again.
enum API_AVAILABLE(ios(12.0), watchos(5.0), tvos(14.0)) API_UNAVAILABLE(macos) INPlaybackRepeatMode : NSInteger {
    /// It isn't known.
    INPlaybackRepeatModeUnknown = 0,
    /// None of them.
    INPlaybackRepeatModeNone,
    /// All.
    INPlaybackRepeatModeAll,
    /// One.
    INPlaybackRepeatModeOne
};

#ifdef __cplusplus
}
#endif
