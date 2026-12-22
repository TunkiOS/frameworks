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

API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INBillDetails : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithBillType:(INBillType)billType paymentStatus:(INPaymentStatus)paymentStatus billPayee:(nullable INBillPayee *)billPayee amountDue:(nullable INCurrencyAmount *)amountDue minimumDue:(nullable INCurrencyAmount *)minimumDue lateFee:(nullable INCurrencyAmount *)lateFee dueDate:(nullable NSDateComponents *)dueDate paymentDate:(nullable NSDateComponents *)paymentDate __attribute__((objc_designated_initializer));
@property (readwrite, copy, atomic, nullable) INBillPayee *billPayee;
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *amountDue;
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *minimumDue;
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *lateFee;
@property (readwrite, copy, atomic, nullable) NSDateComponents *dueDate;
@property (readwrite, copy, atomic, nullable) NSDateComponents *paymentDate;
@property (assign, readwrite, atomic) INBillType billType;
@property (assign, readwrite, atomic) INPaymentStatus paymentStatus;
@end

#ifdef __cplusplus
}
#endif
