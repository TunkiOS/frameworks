#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INLocationSearchType : NSInteger;
typedef enum INLocationSearchType INLocationSearchType;

/// Which place of a task is meant.
enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INLocationSearchType : NSInteger {
    /// It isn't known.
    INLocationSearchTypeUnknown = 0,
    /// By the place that reminds of them.
    INLocationSearchTypeByLocationTrigger
};

#ifdef __cplusplus
}
#endif
