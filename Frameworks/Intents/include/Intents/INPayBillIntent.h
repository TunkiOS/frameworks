#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INBillType.h>

@class INBillPayee;
@class INBillPayeeResolutionResult;
@class INBillTypeResolutionResult;
@class INDateComponentsRange;
@class INDateComponentsRangeResolutionResult;
@class INPaymentAccount;
@class INPaymentAccountResolutionResult;
@class INPaymentAmount;
@class INPaymentAmountResolutionResult;
@class INStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INPayBillIntent : INIntent
- (nonnull instancetype)initWithBillPayee:(nullable INBillPayee *)billPayee fromAccount:(nullable INPaymentAccount *)fromAccount transactionAmount:(nullable INPaymentAmount *)transactionAmount transactionScheduledDate:(nullable INDateComponentsRange *)transactionScheduledDate transactionNote:(nullable NSString *)transactionNote billType:(INBillType)billType dueDate:(nullable INDateComponentsRange *)dueDate __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INBillPayee *billPayee;
@property (readonly, copy, atomic, nullable) INPaymentAccount *fromAccount;
@property (readonly, copy, atomic, nullable) INPaymentAmount *transactionAmount;
@property (readonly, copy, atomic, nullable) INDateComponentsRange *transactionScheduledDate;
@property (readonly, copy, atomic, nullable) NSString *transactionNote;
@property (readonly, assign, atomic) INBillType billType;
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dueDate;
@end

@class INPayBillIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INPayBillIntentHandling <NSObject>
- (void)handlePayBill:(nonnull INPayBillIntent *)intent completion:(nonnull void (^)(INPayBillIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmPayBill:(nonnull INPayBillIntent *)intent completion:(nonnull void (^)(INPayBillIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveBillPayeeForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INBillPayeeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveBillPayee(for:with:)")));
- (void)resolveFromAccountForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INPaymentAccountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveFromAccount(for:with:)")));
- (void)resolveTransactionAmountForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INPaymentAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionAmount(for:with:)")));
- (void)resolveTransactionScheduledDateForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionScheduledDate(for:with:)")));
- (void)resolveTransactionNoteForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionNote(for:with:)")));
- (void)resolveBillTypeForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INBillTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveBillType(for:with:)")));
- (void)resolveDueDateForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDueDate(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
