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

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INRentalCarReservation : INReservation <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL rentalCar:(nonnull INRentalCar *)rentalCar rentalDuration:(nonnull INDateComponentsRange *)rentalDuration pickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), watchos(7.0));
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions rentalCar:(nonnull INRentalCar *)rentalCar rentalDuration:(nonnull INDateComponentsRange *)rentalDuration pickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation;
@property (readonly, copy, atomic) INRentalCar * _Nonnull rentalCar;
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull rentalDuration;
@property (readonly, copy, atomic, nullable) CLPlacemark *pickupLocation;
@property (readonly, copy, atomic, nullable) CLPlacemark *dropOffLocation;
@end

#ifdef __cplusplus
}
#endif
