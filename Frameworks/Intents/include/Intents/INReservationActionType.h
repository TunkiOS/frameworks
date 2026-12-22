#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INReservationActionType : NSInteger;
typedef enum INReservationActionType INReservationActionType;

enum API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos) INReservationActionType : NSInteger {
    INReservationActionTypeUnknown = 0,
    INReservationActionTypeCheckIn
};

#ifdef __cplusplus
}
#endif
