#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCarDefroster : NSInteger;
typedef enum INCarDefroster INCarDefroster;

/// The heated windows of a car.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INCarDefroster : NSInteger {
    /// It isn't known.
    INCarDefrosterUnknown = 0,
    /// Front.
    INCarDefrosterFront,
    /// Rear.
    INCarDefrosterRear,
    /// All.
    INCarDefrosterAll
};

#ifdef __cplusplus
}
#endif
