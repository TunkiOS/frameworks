#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INAmountType.h>

@class INCurrencyAmount;

#ifdef __cplusplus
extern "C" {
#endif

/// An amount to pay, or which one is meant.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPaymentAmount : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithAmountType:(INAmountType)amountType amount:(nonnull INCurrencyAmount *)amount __attribute__((objc_designated_initializer));
/// The amount.
@property (readonly, copy, atomic, nullable) INCurrencyAmount *amount;
/// The amount type.
@property (readonly, assign, atomic) INAmountType amountType;
@end

#ifdef __cplusplus
}
#endif
