#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INCarSeat : NSInteger;
typedef enum INCarSeat INCarSeat;

/// The seats of a car.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos) INCarSeat : NSInteger {
    /// It isn't known.
    INCarSeatUnknown = 0,
    /// Driver.
    INCarSeatDriver,
    /// Passenger.
    INCarSeatPassenger,
    /// Front left.
    INCarSeatFrontLeft,
    /// Front right.
    INCarSeatFrontRight,
    /// Front.
    INCarSeatFront,
    /// Rear left.
    INCarSeatRearLeft,
    /// Rear right.
    INCarSeatRearRight,
    /// Rear.
    INCarSeatRear,
    /// Third row left.
    INCarSeatThirdRowLeft,
    /// Third row right.
    INCarSeatThirdRowRight,
    /// Third row.
    INCarSeatThirdRow,
    /// All.
    INCarSeatAll
};

#ifdef __cplusplus
}
#endif
