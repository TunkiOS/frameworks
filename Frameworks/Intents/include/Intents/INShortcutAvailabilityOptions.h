#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INShortcutAvailabilityOptions : NSUInteger;
typedef enum INShortcutAvailabilityOptions INShortcutAvailabilityOptions;

/// What a shortcut is good for, as a set.
enum API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos) INShortcutAvailabilityOptions : NSUInteger {
    /// Sleep mindfulness.
    INShortcutAvailabilityOptionSleepMindfulness = (1UL << 0),
    /// Sleep journaling.
    INShortcutAvailabilityOptionSleepJournaling = (1UL << 1),
    /// Sleep music.
    INShortcutAvailabilityOptionSleepMusic = (1UL << 2),
    /// Sleep podcasts.
    INShortcutAvailabilityOptionSleepPodcasts = (1UL << 3),
    /// Sleep reading.
    INShortcutAvailabilityOptionSleepReading = (1UL << 4),
    /// Sleep wrap up your day.
    INShortcutAvailabilityOptionSleepWrapUpYourDay = (1UL << 5),
    /// Sleep yoga and stretching.
    INShortcutAvailabilityOptionSleepYogaAndStretching = (1UL << 6)
};

#ifdef __cplusplus
}
#endif
