#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INTemporalEventTriggerTypeOptions : NSUInteger;
typedef enum INTemporalEventTriggerTypeOptions INTemporalEventTriggerTypeOptions;

enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INTemporalEventTriggerTypeOptions : NSUInteger {
    INTemporalEventTriggerTypeOptionNotScheduled = (1UL << 0),
    INTemporalEventTriggerTypeOptionScheduledNonRecurring = (1UL << 1),
    INTemporalEventTriggerTypeOptionScheduledRecurring = (1UL << 2)
};

#ifdef __cplusplus
}
#endif
