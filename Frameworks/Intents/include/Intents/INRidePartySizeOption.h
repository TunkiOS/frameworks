#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INPriceRange;

#ifdef __cplusplus
extern "C" {
#endif

/// How many can ride for which price.
API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos)
@interface INRidePartySizeOption : NSObject <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithPartySizeRange:(NSRange)partySizeRange sizeDescription:(nonnull NSString *)sizeDescription priceRange:(nullable INPriceRange *)priceRange __attribute__((objc_designated_initializer));
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// The party size range.
@property (readonly, atomic) NSRange partySizeRange;
/// The size description.
@property (readonly, atomic) NSString * _Nonnull sizeDescription;
/// The price range.
@property (readonly, atomic, nullable) INPriceRange *priceRange;
@end

#ifdef __cplusplus
}
#endif
