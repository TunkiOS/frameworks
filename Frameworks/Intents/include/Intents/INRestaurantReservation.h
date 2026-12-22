#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INReservation.h>

@class CLPlacemark;
@class INDateComponentsRange;
@class INSpeakableString;
@class INReservationAction;

#ifdef __cplusplus
extern "C" {
#endif

/// A reservation: restaurant.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INRestaurantReservation : INReservation <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL reservationDuration:(nonnull INDateComponentsRange *)reservationDuration partySize:(nullable NSNumber *)partySize restaurantLocation:(nonnull CLPlacemark *)restaurantLocation __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(14.0), watchos(7.0));
/// Makes one from the given parts.
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions reservationDuration:(nonnull INDateComponentsRange *)reservationDuration partySize:(nullable NSNumber *)partySize restaurantLocation:(nonnull CLPlacemark *)restaurantLocation __attribute__((swift_private));
/// The reservation duration.
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull reservationDuration;
/// How many people there are.
@property (readonly, copy, atomic, nullable) NSNumber *partySize __attribute__((swift_private));
/// The restaurant location.
@property (readonly, copy, atomic) CLPlacemark * _Nonnull restaurantLocation;
@end

#ifdef __cplusplus
}
#endif
