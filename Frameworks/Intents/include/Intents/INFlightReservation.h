#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INReservation.h>

@class INFlight;
@class INSeat;
@class INReservationAction;

#ifdef __cplusplus
extern "C" {
#endif

/// A reservation: flight.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INFlightReservation : INReservation <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL reservedSeat:(nullable INSeat *)reservedSeat flight:(nonnull INFlight *)flight __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), watchos(7.0));
/// Makes one from the given parts.
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions reservedSeat:(nullable INSeat *)reservedSeat flight:(nonnull INFlight *)flight;
/// The reserved seat.
@property (readonly, copy, atomic, nullable) INSeat *reservedSeat;
/// The flight.
@property (readonly, copy, atomic) INFlight * _Nonnull flight;
@end

#ifdef __cplusplus
}
#endif
