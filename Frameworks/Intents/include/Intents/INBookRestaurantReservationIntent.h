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

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INBookRestaurantReservationIntent : INIntent <NSCopying>
- (nonnull instancetype)initWithRestaurant:(nonnull INRestaurant *)restaurant bookingDateComponents:(nonnull NSDateComponents *)bookingDateComponents partySize:(NSUInteger)partySize bookingIdentifier:(nullable NSString *)bookingIdentifier guest:(nullable INRestaurantGuest *)guest selectedOffer:(nullable INRestaurantOffer *)selectedOffer guestProvidedSpecialRequestText:(nullable NSString *)guestProvidedSpecialRequestText API_AVAILABLE(ios(11.0));
@property (copy, atomic) INRestaurant * _Nonnull restaurant;
@property (copy, atomic) NSDateComponents * _Nonnull bookingDateComponents;
@property (atomic) NSUInteger partySize;
@property (copy, atomic, nullable) NSString *bookingIdentifier;
@property (copy, atomic, nullable) INRestaurantGuest *guest;
@property (copy, atomic, nullable) INRestaurantOffer *selectedOffer;
@property (copy, atomic, nullable) NSString *guestProvidedSpecialRequestText;
@end

@class INBookRestaurantReservationIntentResponse;

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INBookRestaurantReservationIntentHandling <NSObject>
- (void)handleBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent completion:(nonnull void (^)(INBookRestaurantReservationIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(bookRestaurantReservation:completion:)")));
@optional
- (void)confirmBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent completion:(nonnull void (^)(INBookRestaurantReservationIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(bookRestaurantReservation:completion:)")));
- (void)resolveRestaurantForBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent withCompletion:(nonnull void (^)(INRestaurantResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRestaurant(for:completion:)")));
- (void)resolveBookingDateComponentsForBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveBookingDateComponents(for:completion:)")));
- (void)resolvePartySizeForBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePartySize(for:completion:)")));
- (void)resolveGuestForBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent withCompletion:(nonnull void (^)(INRestaurantGuestResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGuest(for:completion:)")));
- (void)resolveGuestProvidedSpecialRequestTextForBookRestaurantReservation:(nonnull INBookRestaurantReservationIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGuestProvidedSpecialRequestText(for:completion:)")));
@end

#ifdef __cplusplus
}
#endif
