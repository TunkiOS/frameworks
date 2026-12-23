#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INBillType.h>
#import <Intents/INPaymentStatus.h>

@class INBillPayee;
@class INCurrencyAmount;

#ifdef __cplusplus
extern "C" {
#endif

/// What is known of a bill.
API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INBillDetails : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nullable instancetype)initWithBillType:(INBillType)billType paymentStatus:(INPaymentStatus)paymentStatus billPayee:(nullable INBillPayee *)billPayee amountDue:(nullable INCurrencyAmount *)amountDue minimumDue:(nullable INCurrencyAmount *)minimumDue lateFee:(nullable INCurrencyAmount *)lateFee dueDate:(nullable NSDateComponents *)dueDate paymentDate:(nullable NSDateComponents *)paymentDate __attribute__((objc_designated_initializer));
/// The bill payee.
@property (readwrite, copy, atomic, nullable) INBillPayee *billPayee;
/// The amount due.
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *amountDue;
/// The minimum due.
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *minimumDue;
/// The late fee.
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *lateFee;
/// The due date.
@property (readwrite, copy, atomic, nullable) NSDateComponents *dueDate;
/// The payment date.
@property (readwrite, copy, atomic, nullable) NSDateComponents *paymentDate;
/// The bill type.
@property (assign, readwrite, atomic) INBillType billType;
/// The payment status.
@property (assign, readwrite, atomic) INPaymentStatus paymentStatus;
@end

#ifdef __cplusplus
}
#endif
