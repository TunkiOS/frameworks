#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INDayOfWeekOptions : NSUInteger;
typedef enum INDayOfWeekOptions INDayOfWeekOptions;

/// Days of the week, as a set.
enum API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos) INDayOfWeekOptions : NSUInteger {
    /// Monday.
    INDayOfWeekOptionMonday = (1UL << 0),
    /// Tuesday.
    INDayOfWeekOptionTuesday = (1UL << 1),
    /// Wednesday.
    INDayOfWeekOptionWednesday = (1UL << 2),
    /// Thursday.
    INDayOfWeekOptionThursday = (1UL << 3),
    /// Friday.
    INDayOfWeekOptionFriday = (1UL << 4),
    /// Saturday.
    INDayOfWeekOptionSaturday = (1UL << 5),
    /// Sunday.
    INDayOfWeekOptionSunday = (1UL << 6)
};

#ifdef __cplusplus
}
#endif
