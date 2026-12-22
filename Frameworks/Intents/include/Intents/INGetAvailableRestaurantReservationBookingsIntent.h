#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INRestaurant.h>
#import <Intents/INRestaurantResolutionResult.h>
#import <Intents/INIntegerResolutionResult.h>
#import <Intents/INDateComponentsResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A request to get available restaurant reservation bookings.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetAvailableRestaurantReservationBookingsIntent : INIntent <NSCopying>
/// Makes one from the given parts.
- (nonnull instancetype)initWithRestaurant:(nonnull INRestaurant *)restaurant partySize:(NSUInteger)partySize preferredBookingDateComponents:(nullable NSDateComponents *)preferredBookingDateComponents maximumNumberOfResults:(nullable NSNumber *)maximumNumberOfResults earliestBookingDateForResults:(nullable NSDate *)earliestBookingDateForResults latestBookingDateForResults:(nullable NSDate *)latestBookingDateForResults API_AVAILABLE(ios(11.0));
/// The restaurant.
@property (copy, atomic) INRestaurant * _Nonnull restaurant;
/// How many people there are.
@property (atomic) NSUInteger partySize;
/// The preferred booking date components.
@property (copy, atomic, nullable) NSDateComponents *preferredBookingDateComponents;
/// How many to find at most.
@property (copy, atomic, nullable) NSNumber *maximumNumberOfResults;
/// The earliest booking date for results.
@property (copy, atomic, nullable) NSDate *earliestBookingDateForResults;
/// The latest booking date for results.
@property (copy, atomic, nullable) NSDate *latestBookingDateForResults;
@end

@class INGetAvailableRestaurantReservationBookingsIntentResponse;

/// Something that can get available restaurant reservation bookings.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INGetAvailableRestaurantReservationBookingsIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleGetAvailableRestaurantReservationBookings:(nonnull INGetAvailableRestaurantReservationBookingsIntent *)intent completion:(nonnull void (^)(INGetAvailableRestaurantReservationBookingsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(getAvailableRestaurantReservationBookings:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmGetAvailableRestaurantReservationBookings:(nonnull INGetAvailableRestaurantReservationBookingsIntent *)intent completion:(nonnull void (^)(INGetAvailableRestaurantReservationBookingsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(getAvailableRestaurantReservationBookings:completion:)")));
/// Looks at the restaurant, and calls the block with what the app makes of it.
- (void)resolveRestaurantForGetAvailableRestaurantReservationBookings:(nonnull INGetAvailableRestaurantReservationBookingsIntent *)intent withCompletion:(nonnull void (^)(INRestaurantResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRestaurant(for:completion:)")));
/// Looks at the party size, and calls the block with what the app makes of it.
- (void)resolvePartySizeForGetAvailableRestaurantReservationBookings:(nonnull INGetAvailableRestaurantReservationBookingsIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePartySize(for:completion:)")));
/// Looks at the preferred booking date components, and calls the block with what the app makes of it.
- (void)resolvePreferredBookingDateComponentsForGetAvailableRestaurantReservationBookings:(nonnull INGetAvailableRestaurantReservationBookingsIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePreferredBookingDateComponents(for:completion:)")));
@end

#ifdef __cplusplus
}
#endif
