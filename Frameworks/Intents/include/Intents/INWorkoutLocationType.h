#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INWorkoutLocationType : NSInteger;
typedef enum INWorkoutLocationType INWorkoutLocationType;

/// Where to work out.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INWorkoutLocationType : NSInteger {
    /// It isn't known.
    INWorkoutLocationTypeUnknown = 0,
    /// Outdoor.
    INWorkoutLocationTypeOutdoor,
    /// Indoor.
    INWorkoutLocationTypeIndoor
};

#ifdef __cplusplus
}
#endif
