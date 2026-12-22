#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INRestaurantReservationBooking.h>
#import <Intents/INRestaurantGuest.h>
#import <Intents/INRestaurantOffer.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRestaurantReservationUserBookingStatus : NSUInteger;
typedef enum INRestaurantReservationUserBookingStatus INRestaurantReservationUserBookingStatus;

/// How far a restaurant is with a reservation.
enum INRestaurantReservationUserBookingStatus : NSUInteger {
    /// Pending.
    INRestaurantReservationUserBookingStatusPending,
    /// Confirmed.
    INRestaurantReservationUserBookingStatusConfirmed,
    /// No.
    INRestaurantReservationUserBookingStatusDenied
};

/// A table that was reserved.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantReservationUserBooking : INRestaurantReservationBooking <NSCopying>
/// Makes one from the given parts.
- (nonnull instancetype)initWithRestaurant:(nonnull INRestaurant *)restaurant bookingDate:(nonnull NSDate *)bookingDate partySize:(NSUInteger)partySize bookingIdentifier:(nonnull NSString *)bookingIdentifier guest:(nonnull INRestaurantGuest *)guest status:(INRestaurantReservationUserBookingStatus)status dateStatusModified:(nonnull NSDate *)dateStatusModified;
/// The guest.
@property (copy, atomic) INRestaurantGuest * _Nonnull guest;
/// The advisement text.
@property (copy, atomic, nullable) NSString *advisementText;
/// The selected offer.
@property (copy, atomic, nullable) INRestaurantOffer *selectedOffer;
/// The guest provided special request text.
@property (copy, atomic, nullable) NSString *guestProvidedSpecialRequestText;
/// How it is.
@property (atomic) INRestaurantReservationUserBookingStatus status;
/// The date status modified.
@property (copy, atomic) NSDate * _Nonnull dateStatusModified;
@end

#ifdef __cplusplus
}
#endif
