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

/// A kind of ride that is offered.
API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos)
@interface INRideOption : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithName:(nonnull NSString *)name estimatedPickupDate:(nonnull NSDate *)estimatedPickupDate __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)decoder __attribute__((objc_designated_initializer));
/// Its name.
@property (readwrite, copy, atomic) NSString * _Nonnull name;
/// The estimated pickup date.
@property (readwrite, copy, atomic) NSDate * _Nonnull estimatedPickupDate;
/// The price range.
@property (readwrite, copy, atomic, nullable) INPriceRange *priceRange;
/// Whether the price depends on the way.
@property (readwrite, copy, atomic, nullable) NSNumber *usesMeteredFare __attribute__((swift_private));
/// The disclaimer message.
@property (readwrite, copy, atomic, nullable) NSString *disclaimerMessage;
/// The available party size options.
@property (readwrite, copy, atomic, nullable) NSArray<INRidePartySizeOption *> *availablePartySizeOptions;
/// The available party size options selection prompt.
@property (readwrite, copy, atomic, nullable) NSString *availablePartySizeOptionsSelectionPrompt;
/// The special pricing.
@property (readwrite, copy, atomic, nullable) NSString *specialPricing;
/// The special pricing badge image.
@property (readwrite, copy, atomic, nullable) INImage *specialPricingBadgeImage;
/// The fare line items.
@property (readwrite, copy, atomic, nullable) NSArray<INRideFareLineItem *> *fareLineItems;
/// The user activity for booking in application.
@property (readwrite, atomic, strong, nullable) NSUserActivity *userActivityForBookingInApplication;
@end

/// Older ways for the ride option.
@interface INRideOption(Deprecated)
/// What tells it from others.
@property (copy, nonatomic, nullable) NSString *identifier;
@end

#ifdef __cplusplus
}
#endif
