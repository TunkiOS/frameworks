#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INDateSearchType : NSInteger;
typedef enum INDateSearchType INDateSearchType;

/// Which date of a note or task is meant.
enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INDateSearchType : NSInteger {
    /// It isn't known.
    INDateSearchTypeUnknown = 0,
    /// By due date.
    INDateSearchTypeByDueDate,
    /// By modified date.
    INDateSearchTypeByModifiedDate,
    /// By created date.
    INDateSearchTypeByCreatedDate
};

#ifdef __cplusplus
}
#endif
