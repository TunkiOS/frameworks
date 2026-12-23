#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INReservation.h>

@class CLPlacemark;
@class INDateComponentsRange;
@class INRentalCar;
@class INReservation;
@class INReservationAction;

#ifdef __cplusplus
extern "C" {
#endif

/// A reservation: rental car.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INRentalCarReservation : INReservation <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL rentalCar:(nonnull INRentalCar *)rentalCar rentalDuration:(nonnull INDateComponentsRange *)rentalDuration pickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), watchos(7.0));
/// Makes one from the given parts.
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions rentalCar:(nonnull INRentalCar *)rentalCar rentalDuration:(nonnull INDateComponentsRange *)rentalDuration pickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation;
/// The rental car.
@property (readonly, copy, atomic) INRentalCar * _Nonnull rentalCar;
/// The rental duration.
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull rentalDuration;
/// The pickup location.
@property (readonly, copy, atomic, nullable) CLPlacemark *pickupLocation;
/// The drop off location.
@property (readonly, copy, atomic, nullable) CLPlacemark *dropOffLocation;
@end

#ifdef __cplusplus
}
#endif
