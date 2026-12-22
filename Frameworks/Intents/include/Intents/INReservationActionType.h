#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INReservationActionType : NSInteger;
typedef enum INReservationActionType INReservationActionType;

/// What can be done with a reservation.
enum API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos) INReservationActionType : NSInteger {
    /// It isn't known.
    INReservationActionTypeUnknown = 0,
    /// Check in.
    INReservationActionTypeCheckIn
};

#ifdef __cplusplus
}
#endif
