#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRecurrenceFrequency : NSInteger;
typedef enum INRecurrenceFrequency INRecurrenceFrequency;

enum API_AVAILABLE(ios(11.0), macos(10.13), watchos(4.0)) API_UNAVAILABLE(tvos) INRecurrenceFrequency : NSInteger {
    INRecurrenceFrequencyUnknown = 0,
    INRecurrenceFrequencyMinute,
    INRecurrenceFrequencyHourly,
    INRecurrenceFrequencyDaily,
    INRecurrenceFrequencyWeekly,
    INRecurrenceFrequencyMonthly,
    INRecurrenceFrequencyYearly
};

#ifdef __cplusplus
}
#endif
