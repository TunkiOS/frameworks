#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INReservation.h>

@class INBoatTrip;
@class INReservation;
@class INSeat;

#ifdef __cplusplus
extern "C" {
#endif

/// A reservation: boat.
API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INBoatReservation : INReservation <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL reservedSeat:(nullable INSeat *)reservedSeat boatTrip:(nullable INBoatTrip *)boatTrip __attribute__((objc_designated_initializer));
/// The reserved seat.
@property (readonly, copy, atomic, nullable) INSeat *reservedSeat;
/// The boat trip.
@property (readonly, copy, atomic, nullable) INBoatTrip *boatTrip;
@end

#ifdef __cplusplus
}
#endif
