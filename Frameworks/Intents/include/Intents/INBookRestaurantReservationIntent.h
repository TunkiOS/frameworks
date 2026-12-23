#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INRestaurant.h>
#import <Intents/INRestaurantOffer.h>
#import <Intents/INRestaurantGuest.h>
#import <Intents/INRestaurantResolutionResult.h>
#import <Intents/INIntegerResolutionResult.h>
#import <Intents/INRestaurantGuestResolutionResult.h>
#import <Intents/INStringResolutionResult.h>
#import <Intents/INDateComponentsResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A request to book restaurant reservation.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INBookRestaurantReservationIntent : INIntent <NSCopying>
/// Makes one from the given parts.
- (nonnull instancetype)initWithRestaurant:(nonnull INRestaurant *)restaurant bookingDateComponents:(nonnull NSDateComponents *)bookingDateComponents partySize:(NSUInteger)partySize bookingIdentifier:(nullable NSString *)bookingIdentifier guest:(nullable INRestaurantGuest *)guest selectedOffer:(nullable INRestaurantOffer *)selectedOffer guestProvidedSpecialRequestText:(nullable NSString *)guestProvidedSpecialRequestText API_AVAILABLE(ios(11.0));
/// The restaurant.
@property (copy, atomic) INRestaurant * _Nonnull restaurant;
/// The booking date components.
@property (copy, atomic) NSDateComponents * _Nonnull bookingDateComponents;
/// How many people there are.
@property (atomic) NSUInteger partySize;
/// The booking identifier.
@property (copy, atomic, nullable) NSString *bookingIdentifier;
/// The guest.
@property (copy, atomic, nullable) INRestaurantGuest *guest;
/// The selected offer.
@property (copy, atomic, nullable) INRestaurantOffer *selectedOffer;
/// The guest provided special request text.
@property (copy, atomic, nullable) NSString *guestProvidedSpecialRequestText;
@end

@class INBookRestaurantReservationIntentResponse;

/// Something that can book restaurant reservation.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INBookRestaurantReservationIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent completion:(nonnull void (^)(INBookRestaurantReservationIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(bookRestaurantReservation:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent completion:(nonnull void (^)(INBookRestaurantReservationIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(bookRestaurantReservation:completion:)")));
/// Looks at the restaurant, and calls the block with what the app makes of it.
- (void)resolveRestaurantForBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent withCompletion:(nonnull void (^)(INRestaurantResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRestaurant(for:completion:)")));
/// Looks at the booking date components, and calls the block with what the app makes of it.
- (void)resolveBookingDateComponentsForBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveBookingDateComponents(for:completion:)")));
/// Looks at the party size, and calls the block with what the app makes of it.
- (void)resolvePartySizeForBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePartySize(for:completion:)")));
/// Looks at the guest, and calls the block with what the app makes of it.
- (void)resolveGuestForBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent withCompletion:(nonnull void (^)(INRestaurantGuestResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGuest(for:completion:)")));
/// Looks at the guest provided special request text, and calls the block with what the app makes of it.
- (void)resolveGuestProvidedSpecialRequestTextForBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGuestProvidedSpecialRequestText(for:completion:)")));
@end

#ifdef __cplusplus
}
#endif
