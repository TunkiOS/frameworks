#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INTaskPriority : NSInteger;
typedef enum INTaskPriority INTaskPriority;

/// Whether a task is important.
enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INTaskPriority : NSInteger {
    /// It isn't known.
    INTaskPriorityUnknown = 0,
    /// Not flagged.
    INTaskPriorityNotFlagged,
    /// Flagged.
    INTaskPriorityFlagged
};

#ifdef __cplusplus
}
#endif
