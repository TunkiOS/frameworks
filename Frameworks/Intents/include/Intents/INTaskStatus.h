#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INTaskStatus : NSInteger;
typedef enum INTaskStatus INTaskStatus;

/// Whether a task is done.
enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INTaskStatus : NSInteger {
    /// It isn't known.
    INTaskStatusUnknown = 0,
    /// Not completed.
    INTaskStatusNotCompleted,
    /// Completed.
    INTaskStatusCompleted
};

#ifdef __cplusplus
}
#endif
