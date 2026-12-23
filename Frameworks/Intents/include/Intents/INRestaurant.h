#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <CoreLocation/CoreLocation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A restaurant.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurant : NSObject <NSSecureCoding, NSCopying>
/// Makes one from the given parts.
- (nonnull instancetype)initWithLocation:(nonnull CLLocation *)location name:(nonnull NSString *)name vendorIdentifier:(nonnull NSString *)vendorIdentifier restaurantIdentifier:(nonnull NSString *)restaurantIdentifier __attribute__((objc_designated_initializer));
/// The location.
@property (copy, atomic) CLLocation * _Nonnull location;
/// Its name.
@property (copy, atomic) NSString * _Nonnull name;
/// The vendor identifier.
@property (copy, atomic) NSString * _Nonnull vendorIdentifier;
/// The restaurant identifier.
@property (copy, atomic) NSString * _Nonnull restaurantIdentifier;
@end

#ifdef __cplusplus
}
#endif
