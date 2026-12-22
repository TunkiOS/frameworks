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

enum INRestaurantReservationUserBookingStatus : NSUInteger {
    INRestaurantReservationUserBookingStatusPending,
    INRestaurantReservationUserBookingStatusConfirmed,
    INRestaurantReservationUserBookingStatusDenied
};

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantReservationUserBooking : INRestaurantReservationBooking <NSCopying>
- (nonnull instancetype)initWithRestaurant:(nonnull INRestaurant *)restaurant bookingDate:(nonnull NSDate *)bookingDate partySize:(NSUInteger)partySize bookingIdentifier:(nonnull NSString *)bookingIdentifier guest:(nonnull INRestaurantGuest *)guest status:(INRestaurantReservationUserBookingStatus)status dateStatusModified:(nonnull NSDate *)dateStatusModified;
@property (copy, atomic) INRestaurantGuest * _Nonnull guest;
@property (copy, atomic, nullable) NSString *advisementText;
@property (copy, atomic, nullable) INRestaurantOffer *selectedOffer;
@property (copy, atomic, nullable) NSString *guestProvidedSpecialRequestText;
@property (atomic) INRestaurantReservationUserBookingStatus status;
@property (copy, atomic) NSDate * _Nonnull dateStatusModified;
@end

#ifdef __cplusplus
}
#endif
