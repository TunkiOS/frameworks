#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRelativeReference : NSInteger;
typedef enum INRelativeReference INRelativeReference;

/// Which one after or before another.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INRelativeReference : NSInteger {
    /// It isn't known.
    INRelativeReferenceUnknown = 0,
    /// Next.
    INRelativeReferenceNext,
    /// Previous.
    INRelativeReferencePrevious
};

#ifdef __cplusplus
}
#endif
