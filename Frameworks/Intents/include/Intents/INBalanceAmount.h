#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INBalanceType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How much is in an account.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INBalanceAmount : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nullable instancetype)initWithAmount:(nonnull NSDecimalNumber *)amount balanceType:(INBalanceType)balanceType __attribute__((objc_designated_initializer));
/// Makes one from the given parts.
- (nonnull instancetype)initWithAmount:(nonnull NSDecimalNumber *)amount currencyCode:(nonnull NSString *)currencyCode __attribute__((objc_designated_initializer));
/// The amount.
@property (readonly, copy, atomic, nullable) NSDecimalNumber *amount;
/// The balance type.
@property (readonly, assign, atomic) INBalanceType balanceType;
/// The currency code.
@property (readonly, copy, atomic, nullable) NSString *currencyCode;
@end

#ifdef __cplusplus
}
#endif
