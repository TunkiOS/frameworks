#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// From one price to another.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPriceRange : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithRangeBetweenPrice:(nonnull NSDecimalNumber *)firstPrice andPrice:(nonnull NSDecimalNumber *)secondPrice currencyCode:(nonnull NSString *)currencyCode __attribute__((swift_name("init(firstPrice:secondPrice:currencyCode:)"))) __attribute__((objc_designated_initializer));
/// Makes one from the given parts.
- (nonnull instancetype)initWithMaximumPrice:(nonnull NSDecimalNumber *)maximumPrice currencyCode:(nonnull NSString *)currencyCode __attribute__((swift_name("init(maximumPrice:currencyCode:)"))) __attribute__((objc_designated_initializer));
/// Makes one from the given parts.
- (nonnull instancetype)initWithMinimumPrice:(nonnull NSDecimalNumber *)minimumPrice currencyCode:(nonnull NSString *)currencyCode __attribute__((swift_name("init(minimumPrice:currencyCode:)"))) __attribute__((objc_designated_initializer));
/// Makes one from the given parts.
- (nonnull instancetype)initWithPrice:(nonnull NSDecimalNumber *)price currencyCode:(nonnull NSString *)currencyCode __attribute__((swift_name("init(price:currencyCode:)")));
/// The minimum price.
@property (readonly, atomic, nullable) NSDecimalNumber *minimumPrice;
/// The maximum price.
@property (readonly, atomic, nullable) NSDecimalNumber *maximumPrice;
/// The currency code.
@property (readonly, atomic) NSString * _Nonnull currencyCode;
@end

#ifdef __cplusplus
}
#endif
