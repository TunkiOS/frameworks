#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INShortcutAvailabilityOptions : NSUInteger;
typedef enum INShortcutAvailabilityOptions INShortcutAvailabilityOptions;

enum API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos) INShortcutAvailabilityOptions : NSUInteger {
    INShortcutAvailabilityOptionSleepMindfulness = (1UL << 0),
    INShortcutAvailabilityOptionSleepJournaling = (1UL << 1),
    INShortcutAvailabilityOptionSleepMusic = (1UL << 2),
    INShortcutAvailabilityOptionSleepPodcasts = (1UL << 3),
    INShortcutAvailabilityOptionSleepReading = (1UL << 4),
    INShortcutAvailabilityOptionSleepWrapUpYourDay = (1UL << 5),
    INShortcutAvailabilityOptionSleepYogaAndStretching = (1UL << 6)
};

#ifdef __cplusplus
}
#endif
