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

/// A payment.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPaymentRecord : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nullable instancetype)initWithPayee:(nullable INPerson *)payee payer:(nullable INPerson *)payer currencyAmount:(nullable INCurrencyAmount *)currencyAmount paymentMethod:(nullable INPaymentMethod *)paymentMethod note:(nullable NSString *)note status:(INPaymentStatus)status feeAmount:(nullable INCurrencyAmount *)feeAmount __attribute__((objc_designated_initializer));
/// Makes one from the given parts.
- (nullable instancetype)initWithPayee:(nullable INPerson *)payee payer:(nullable INPerson *)payer currencyAmount:(nullable INCurrencyAmount *)currencyAmount paymentMethod:(nullable INPaymentMethod *)paymentMethod note:(nullable NSString *)note status:(INPaymentStatus)status;
/// The payee.
@property (readonly, copy, atomic, nullable) INPerson *payee;
/// The payer.
@property (readonly, copy, atomic, nullable) INPerson *payer;
/// The currency amount.
@property (readonly, copy, atomic, nullable) INCurrencyAmount *currencyAmount;
/// The note.
@property (readonly, copy, atomic, nullable) NSString *note;
/// How it is.
@property (readonly, assign, atomic) INPaymentStatus status;
/// The payment method.
@property (readonly, copy, atomic, nullable) INPaymentMethod *paymentMethod;
/// The fee amount.
@property (readonly, copy, atomic, nullable) INCurrencyAmount *feeAmount;
@end

#ifdef __cplusplus
}
#endif
