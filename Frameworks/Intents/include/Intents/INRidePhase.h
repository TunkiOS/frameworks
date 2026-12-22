#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRidePhase : NSInteger;
typedef enum INRidePhase INRidePhase;

enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INRidePhase : NSInteger {
    INRidePhaseUnknown = 0,
    INRidePhaseReceived,
    INRidePhaseConfirmed,
    INRidePhaseOngoing,
    INRidePhaseCompleted,
    INRidePhaseApproachingPickup,
    INRidePhasePickup
};

#ifdef __cplusplus
}
#endif
