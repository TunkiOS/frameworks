#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INRestaurant.h>
#import <Intents/INRestaurantOffer.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A table that can be reserved.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantReservationBooking : NSObject <NSSecureCoding, NSCopying>
/// Makes one from the given parts.
- (nonnull instancetype)initWithRestaurant:(nonnull INRestaurant *)restaurant bookingDate:(nonnull NSDate *)bookingDate partySize:(NSUInteger)partySize bookingIdentifier:(nonnull NSString *)bookingIdentifier __attribute__((objc_designated_initializer));
/// The restaurant.
@property (copy, atomic) INRestaurant * _Nonnull restaurant;
/// The booking description.
@property (copy, atomic, nullable) NSString *bookingDescription;
/// The booking date.
@property (copy, atomic) NSDate * _Nonnull bookingDate;
/// How many people there are.
@property (atomic) NSUInteger partySize;
/// The booking identifier.
@property (copy, atomic) NSString * _Nonnull bookingIdentifier;
/// Whether it can be reserved.
@property (getter=isBookingAvailable, atomic) BOOL bookingAvailable;
/// The offers.
@property (copy, atomic, nullable) NSArray<INRestaurantOffer *> *offers;
/// Whether someone has to agree first.
@property (atomic) BOOL requiresManualRequest;
/// Whether an email address is needed.
@property (atomic) BOOL requiresEmailAddress;
/// Whether a name is needed.
@property (atomic) BOOL requiresName;
/// Whether a phone number is needed.
@property (atomic) BOOL requiresPhoneNumber;
@end

#ifdef __cplusplus
}
#endif
