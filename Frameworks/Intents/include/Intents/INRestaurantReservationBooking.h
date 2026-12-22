#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INRestaurant.h>
#import <Intents/INRestaurantOffer.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantReservationBooking : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithRestaurant:(nonnull INRestaurant *)restaurant bookingDate:(nonnull NSDate *)bookingDate partySize:(NSUInteger)partySize bookingIdentifier:(nonnull NSString *)bookingIdentifier __attribute__((objc_designated_initializer));
@property (copy, atomic) INRestaurant * _Nonnull restaurant;
@property (copy, atomic, nullable) NSString *bookingDescription;
@property (copy, atomic) NSDate * _Nonnull bookingDate;
@property (atomic) NSUInteger partySize;
@property (copy, atomic) NSString * _Nonnull bookingIdentifier;
@property (getter=isBookingAvailable, atomic) BOOL bookingAvailable;
@property (copy, atomic, nullable) NSArray<INRestaurantOffer *> *offers;
@property (atomic) BOOL requiresManualRequest;
@property (atomic) BOOL requiresEmailAddress;
@property (atomic) BOOL requiresName;
@property (atomic) BOOL requiresPhoneNumber;
@end

#ifdef __cplusplus
}
#endif
