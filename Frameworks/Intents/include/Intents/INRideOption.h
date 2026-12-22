#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INPriceRange;
@class INRidePartySizeOption;
@class INRideFareLineItem;
@class INImage;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos)
@interface INRideOption : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithName:(nonnull NSString *)name estimatedPickupDate:(nonnull NSDate *)estimatedPickupDate __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)decoder __attribute__((objc_designated_initializer));
@property (readwrite, copy, atomic) NSString * _Nonnull name;
@property (readwrite, copy, atomic) NSDate * _Nonnull estimatedPickupDate;
@property (readwrite, copy, atomic, nullable) INPriceRange *priceRange;
@property (readwrite, copy, atomic, nullable) NSNumber *usesMeteredFare __attribute__((swift_private));
@property (readwrite, copy, atomic, nullable) NSString *disclaimerMessage;
@property (readwrite, copy, atomic, nullable) NSArray<INRidePartySizeOption *> *availablePartySizeOptions;
@property (readwrite, copy, atomic, nullable) NSString *availablePartySizeOptionsSelectionPrompt;
@property (readwrite, copy, atomic, nullable) NSString *specialPricing;
@property (readwrite, copy, atomic, nullable) INImage *specialPricingBadgeImage;
@property (readwrite, copy, atomic, nullable) NSArray<INRideFareLineItem *> *fareLineItems;
@property (readwrite, atomic, strong, nullable) NSUserActivity *userActivityForBookingInApplication;
@end

@interface INRideOption(Deprecated)
@property (copy, nonatomic, nullable) NSString *identifier;
@end

#ifdef __cplusplus
}
#endif
