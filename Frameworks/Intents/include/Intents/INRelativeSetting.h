#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRelativeSetting : NSInteger;
typedef enum INRelativeSetting INRelativeSetting;

/// How something is to change.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INRelativeSetting : NSInteger {
    /// It isn't known.
    INRelativeSettingUnknown = 0,
    /// Lowest.
    INRelativeSettingLowest,
    /// Lower.
    INRelativeSettingLower,
    /// Higher.
    INRelativeSettingHigher,
    /// Highest.
    INRelativeSettingHighest
};

#ifdef __cplusplus
}
#endif
