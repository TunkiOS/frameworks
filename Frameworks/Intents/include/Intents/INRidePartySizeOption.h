#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INPriceRange;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos)
@interface INRidePartySizeOption : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithPartySizeRange:(NSRange)partySizeRange sizeDescription:(nonnull NSString *)sizeDescription priceRange:(nullable INPriceRange *)priceRange __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, atomic) NSRange partySizeRange;
@property (readonly, atomic) NSString * _Nonnull sizeDescription;
@property (readonly, atomic, nullable) INPriceRange *priceRange;
@end

#ifdef __cplusplus
}
#endif
