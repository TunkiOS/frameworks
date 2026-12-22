#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INBalanceType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INBalanceAmount : NSObject <NSCopying, NSSecureCoding>
- (nonnull id)init __attribute__((unavailable));
- (nullable instancetype)initWithAmount:(nonnull NSDecimalNumber *)amount balanceType:(INBalanceType)balanceType __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithAmount:(nonnull NSDecimalNumber *)amount currencyCode:(nonnull NSString *)currencyCode __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSDecimalNumber *amount;
@property (readonly, assign, atomic) INBalanceType balanceType;
@property (readonly, copy, atomic, nullable) NSString *currencyCode;
@end

#ifdef __cplusplus
}
#endif
