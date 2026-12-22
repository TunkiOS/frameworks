#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INReservation.h>

@class INSeat;
@class INTicketedEvent;
@class INSpeakableString;
@class INReservationAction;

#ifdef __cplusplus
extern "C" {
#endif

/// A reservation: ticketed event.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INTicketedEventReservation : INReservation <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL reservedSeat:(nullable INSeat *)reservedSeat event:(nonnull INTicketedEvent *)event __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), watchos(7.0));
/// Makes one from the given parts.
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions reservedSeat:(nullable INSeat *)reservedSeat event:(nonnull INTicketedEvent *)event;
/// The event.
@property (readonly, copy, atomic) INTicketedEvent * _Nonnull event;
/// The reserved seat.
@property (readonly, copy, atomic, nullable) INSeat *reservedSeat;
@end

#ifdef __cplusplus
}
#endif
