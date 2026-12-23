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

/// A request to pay bill.
API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INPayBillIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithBillPayee:(nullable INBillPayee *)billPayee fromAccount:(nullable INPaymentAccount *)fromAccount transactionAmount:(nullable INPaymentAmount *)transactionAmount transactionScheduledDate:(nullable INDateComponentsRange *)transactionScheduledDate transactionNote:(nullable NSString *)transactionNote billType:(INBillType)billType dueDate:(nullable INDateComponentsRange *)dueDate __attribute__((objc_designated_initializer));
/// The bill payee.
@property (readonly, copy, atomic, nullable) INBillPayee *billPayee;
/// The from account.
@property (readonly, copy, atomic, nullable) INPaymentAccount *fromAccount;
/// The transaction amount.
@property (readonly, copy, atomic, nullable) INPaymentAmount *transactionAmount;
/// The transaction scheduled date.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *transactionScheduledDate;
/// The transaction note.
@property (readonly, copy, atomic, nullable) NSString *transactionNote;
/// The bill type.
@property (readonly, assign, atomic) INBillType billType;
/// The due date.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dueDate;
@end

@class INPayBillIntentResponse;

/// Something that can pay bill.
API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INPayBillIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handlePayBill:(nonnull INPayBillIntent *)intent completion:(nonnull void (^)(INPayBillIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmPayBill:(nonnull INPayBillIntent *)intent completion:(nonnull void (^)(INPayBillIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the bill payee, and calls the block with what the app makes of it.
- (void)resolveBillPayeeForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INBillPayeeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveBillPayee(for:with:)")));
/// Looks at the from account, and calls the block with what the app makes of it.
- (void)resolveFromAccountForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INPaymentAccountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveFromAccount(for:with:)")));
/// Looks at the transaction amount, and calls the block with what the app makes of it.
- (void)resolveTransactionAmountForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INPaymentAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionAmount(for:with:)")));
/// Looks at the transaction scheduled date, and calls the block with what the app makes of it.
- (void)resolveTransactionScheduledDateForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionScheduledDate(for:with:)")));
/// Looks at the transaction note, and calls the block with what the app makes of it.
- (void)resolveTransactionNoteForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionNote(for:with:)")));
/// Looks at the bill type, and calls the block with what the app makes of it.
- (void)resolveBillTypeForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INBillTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveBillType(for:with:)")));
/// Looks at the due date, and calls the block with what the app makes of it.
- (void)resolveDueDateForPayBill:(nonnull INPayBillIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDueDate(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
