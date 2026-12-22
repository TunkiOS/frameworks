#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRidePhase : NSInteger;
typedef enum INRidePhase INRidePhase;

/// How far a ride is.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INRidePhase : NSInteger {
    /// It isn't known.
    INRidePhaseUnknown = 0,
    /// Received.
    INRidePhaseReceived,
    /// Confirmed.
    INRidePhaseConfirmed,
    /// Ongoing.
    INRidePhaseOngoing,
    /// Completed.
    INRidePhaseCompleted,
    /// Approaching pickup.
    INRidePhaseApproachingPickup,
    /// Pickup.
    INRidePhasePickup
};

#ifdef __cplusplus
}
#endif
