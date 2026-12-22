#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRecurrenceFrequency : NSInteger;
typedef enum INRecurrenceFrequency INRecurrenceFrequency;

/// How often something happens.
enum API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos) INRecurrenceFrequency : NSInteger {
    /// It isn't known.
    INRecurrenceFrequencyUnknown = 0,
    /// Minute.
    INRecurrenceFrequencyMinute,
    /// Hourly.
    INRecurrenceFrequencyHourly,
    /// Daily.
    INRecurrenceFrequencyDaily,
    /// Weekly.
    INRecurrenceFrequencyWeekly,
    /// Monthly.
    INRecurrenceFrequencyMonthly,
    /// Yearly.
    INRecurrenceFrequencyYearly
};

#ifdef __cplusplus
}
#endif
