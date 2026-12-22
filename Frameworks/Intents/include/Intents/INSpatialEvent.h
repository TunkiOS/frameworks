#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSpatialEvent : NSInteger;
typedef enum INSpatialEvent INSpatialEvent;

/// Whether a place is reached or left.
enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INSpatialEvent : NSInteger {
    /// It isn't known.
    INSpatialEventUnknown = 0,
    /// Arrive.
    INSpatialEventArrive,
    /// Depart.
    INSpatialEventDepart
};

#ifdef __cplusplus
}
#endif
