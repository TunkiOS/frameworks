#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSortType : NSInteger;
typedef enum INSortType INSortType;

/// How tasks are in order.
enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INSortType : NSInteger {
    /// It isn't known.
    INSortTypeUnknown = 0,
    /// As they are.
    INSortTypeAsIs,
    /// By date.
    INSortTypeByDate
};

#ifdef __cplusplus
}
#endif
