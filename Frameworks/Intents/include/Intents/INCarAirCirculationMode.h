#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCarAirCirculationMode : NSInteger;
typedef enum INCarAirCirculationMode INCarAirCirculationMode;

/// Where a car takes its air from.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INCarAirCirculationMode : NSInteger {
    /// It isn't known.
    INCarAirCirculationModeUnknown = 0,
    /// Fresh air.
    INCarAirCirculationModeFreshAir,
    /// Recirculate air.
    INCarAirCirculationModeRecirculateAir
};

#ifdef __cplusplus
}
#endif
