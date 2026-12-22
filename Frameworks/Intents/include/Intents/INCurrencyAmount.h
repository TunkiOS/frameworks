#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An amount of money.
API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INCurrencyAmount : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithAmount:(nonnull NSDecimalNumber *)amount currencyCode:(nonnull NSString *)currencyCode __attribute__((objc_designated_initializer));
/// The amount.
@property (readonly, copy, atomic, nullable) NSDecimalNumber *amount;
/// The currency code.
@property (readonly, copy, atomic, nullable) NSString *currencyCode;
@end

#ifdef __cplusplus
}
#endif
