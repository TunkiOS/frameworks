#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INReservationStatus : NSInteger;
typedef enum INReservationStatus INReservationStatus;

/// How far a reservation is.
enum API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos) INReservationStatus : NSInteger {
    /// It isn't known.
    INReservationStatusUnknown = 0,
    /// Canceled.
    INReservationStatusCanceled,
    /// Pending.
    INReservationStatusPending,
    /// Hold.
    INReservationStatusHold,
    /// Confirmed.
    INReservationStatusConfirmed
};

#ifdef __cplusplus
}
#endif
