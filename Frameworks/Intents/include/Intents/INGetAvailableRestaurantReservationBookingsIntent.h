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

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetAvailableRestaurantReservationBookingsIntent : INIntent <NSCopying>
- (nonnull instancetype)initWithRestaurant:(nonnull INRestaurant *)restaurant partySize:(NSUInteger)partySize preferredBookingDateComponents:(nullable NSDateComponents *)preferredBookingDateComponents maximumNumberOfResults:(nullable NSNumber *)maximumNumberOfResults earliestBookingDateForResults:(nullable NSDate *)earliestBookingDateForResults latestBookingDateForResults:(nullable NSDate *)latestBookingDateForResults API_AVAILABLE(ios(11.0));
@property (copy, atomic) INRestaurant * _Nonnull restaurant;
@property (atomic) NSUInteger partySize;
@property (copy, atomic, nullable) NSDateComponents *preferredBookingDateComponents;
@property (copy, atomic, nullable) NSNumber *maximumNumberOfResults;
@property (copy, atomic, nullable) NSDate *earliestBookingDateForResults;
@property (copy, atomic, nullable) NSDate *latestBookingDateForResults;
@end

@class INGetAvailableRestaurantReservationBookingsIntentResponse;

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INGetAvailableRestaurantReservationBookingsIntentHandling <NSObject>
- (void)handleGetAvailableRestaurantReservationBookings:(nonnull INGetAvailableRestaurantReservationBookingsIntent *)intent completion:(nonnull void (^)(INGetAvailableRestaurantReservationBookingsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(getAvailableRestaurantReservationBookings:completion:)")));
@optional
- (void)confirmGetAvailableRestaurantReservationBookings:(nonnull INGetAvailableRestaurantReservationBookingsIntent *)intent completion:(nonnull void (^)(INGetAvailableRestaurantReservationBookingsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(getAvailableRestaurantReservationBookings:completion:)")));
- (void)resolveRestaurantForGetAvailableRestaurantReservationBookings:(nonnull INGetAvailableRestaurantReservationBookingsIntent *)intent withCompletion:(nonnull void (^)(INRestaurantResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRestaurant(for:completion:)")));
- (void)resolvePartySizeForGetAvailableRestaurantReservationBookings:(nonnull INGetAvailableRestaurantReservationBookingsIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePartySize(for:completion:)")));
- (void)resolvePreferredBookingDateComponentsForGetAvailableRestaurantReservationBookings:(nonnull INGetAvailableRestaurantReservationBookingsIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePreferredBookingDateComponents(for:completion:)")));
@end

#ifdef __cplusplus
}
#endif
