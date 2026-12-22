#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INAmountType.h>

@class INCurrencyAmount;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPaymentAmount : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithAmountType:(INAmountType)amountType amount:(nonnull INCurrencyAmount *)amount __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INCurrencyAmount *amount;
@property (readonly, assign, atomic) INAmountType amountType;
@end

#ifdef __cplusplus
}
#endif
