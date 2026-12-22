#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INReservation.h>

@class CLPlacemark;
@class INDateComponentsRange;
@class INReservation;
@class INSpeakableString;

#ifdef __cplusplus
extern "C" {
#endif

/// A reservation: lodging.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INLodgingReservation : INReservation <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions URL:(nullable NSURL *)URL lodgingBusinessLocation:(nonnull CLPlacemark *)lodgingBusinessLocation reservationDuration:(nonnull INDateComponentsRange *)reservationDuration numberOfAdults:(nullable NSNumber *)numberOfAdults numberOfChildren:(nullable NSNumber *)numberOfChildren __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(14.0), watchos(7.0));
/// Makes one from the given parts.
- (nonnull instancetype)initWithItemReference:(nonnull INSpeakableString *)itemReference reservationNumber:(nullable NSString *)reservationNumber bookingTime:(nullable NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus reservationHolderName:(nullable NSString *)reservationHolderName actions:(nullable NSArray<INReservationAction *> *)actions lodgingBusinessLocation:(nonnull CLPlacemark *)lodgingBusinessLocation reservationDuration:(nonnull INDateComponentsRange *)reservationDuration numberOfAdults:(nullable NSNumber *)numberOfAdults numberOfChildren:(nullable NSNumber *)numberOfChildren __attribute__((swift_private));
/// The lodging business location.
@property (readonly, copy, atomic) CLPlacemark * _Nonnull lodgingBusinessLocation;
/// The reservation duration.
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull reservationDuration;
/// How many adults there are.
@property (readonly, copy, atomic, nullable) NSNumber *numberOfAdults __attribute__((swift_private));
/// How many children there are.
@property (readonly, copy, atomic, nullable) NSNumber *numberOfChildren __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
