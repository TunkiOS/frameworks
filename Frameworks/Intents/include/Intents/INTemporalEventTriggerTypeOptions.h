#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INTemporalEventTriggerTypeOptions : NSUInteger;
typedef enum INTemporalEventTriggerTypeOptions INTemporalEventTriggerTypeOptions;

/// When a task can be due, as a set.
enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INTemporalEventTriggerTypeOptions : NSUInteger {
    /// Not scheduled.
    INTemporalEventTriggerTypeOptionNotScheduled = (1UL << 0),
    /// Scheduled non recurring.
    INTemporalEventTriggerTypeOptionScheduledNonRecurring = (1UL << 1),
    /// Scheduled recurring.
    INTemporalEventTriggerTypeOptionScheduledRecurring = (1UL << 2)
};

#ifdef __cplusplus
}
#endif
