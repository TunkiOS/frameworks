#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INPaymentStatus.h>

@class INCurrencyAmount;
@class INPaymentMethod;
@class INPerson;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPaymentRecord : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithPayee:(nullable INPerson *)payee payer:(nullable INPerson *)payer currencyAmount:(nullable INCurrencyAmount *)currencyAmount paymentMethod:(nullable INPaymentMethod *)paymentMethod note:(nullable NSString *)note status:(INPaymentStatus)status feeAmount:(nullable INCurrencyAmount *)feeAmount __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithPayee:(nullable INPerson *)payee payer:(nullable INPerson *)payer currencyAmount:(nullable INCurrencyAmount *)currencyAmount paymentMethod:(nullable INPaymentMethod *)paymentMethod note:(nullable NSString *)note status:(INPaymentStatus)status;
@property (readonly, copy, atomic, nullable) INPerson *payee;
@property (readonly, copy, atomic, nullable) INPerson *payer;
@property (readonly, copy, atomic, nullable) INCurrencyAmount *currencyAmount;
@property (readonly, copy, atomic, nullable) NSString *note;
@property (readonly, assign, atomic) INPaymentStatus status;
@property (readonly, copy, atomic, nullable) INPaymentMethod *paymentMethod;
@property (readonly, copy, atomic, nullable) INCurrencyAmount *feeAmount;
@end

#ifdef __cplusplus
}
#endif
