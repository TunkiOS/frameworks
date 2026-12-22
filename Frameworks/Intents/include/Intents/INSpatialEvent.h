#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSpatialEvent : NSInteger;
typedef enum INSpatialEvent INSpatialEvent;

enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INSpatialEvent : NSInteger {
    INSpatialEventUnknown = 0,
    INSpatialEventArrive,
    INSpatialEventDepart
};

#ifdef __cplusplus
}
#endif
