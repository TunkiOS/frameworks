#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INCurrencyAmount : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithAmount:(nonnull NSDecimalNumber *)amount currencyCode:(nonnull NSString *)currencyCode __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSDecimalNumber *amount;
@property (readonly, copy, atomic, nullable) NSString *currencyCode;
@end

#ifdef __cplusplus
}
#endif
