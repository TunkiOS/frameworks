#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INTaskType : NSInteger;
typedef enum INTaskType INTaskType;

/// Whether a task can be done.
enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INTaskType : NSInteger {
    /// It isn't known.
    INTaskTypeUnknown = 0,
    /// Not completable.
    INTaskTypeNotCompletable,
    /// Completable.
    INTaskTypeCompletable
};

#ifdef __cplusplus
}
#endif
