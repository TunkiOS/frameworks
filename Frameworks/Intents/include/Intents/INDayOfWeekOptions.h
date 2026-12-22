#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INDayOfWeekOptions : NSUInteger;
typedef enum INDayOfWeekOptions INDayOfWeekOptions;

enum API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos) INDayOfWeekOptions : NSUInteger {
    INDayOfWeekOptionMonday = (1UL << 0),
    INDayOfWeekOptionTuesday = (1UL << 1),
    INDayOfWeekOptionWednesday = (1UL << 2),
    INDayOfWeekOptionThursday = (1UL << 3),
    INDayOfWeekOptionFriday = (1UL << 4),
    INDayOfWeekOptionSaturday = (1UL << 5),
    INDayOfWeekOptionSunday = (1UL << 6)
};

#ifdef __cplusplus
}
#endif
