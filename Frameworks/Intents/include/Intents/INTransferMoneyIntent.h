#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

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

/// A request to transfer money.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INTransferMoneyIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithFromAccount:(nullable INPaymentAccount *)fromAccount toAccount:(nullable INPaymentAccount *)toAccount transactionAmount:(nullable INPaymentAmount *)transactionAmount transactionScheduledDate:(nullable INDateComponentsRange *)transactionScheduledDate transactionNote:(nullable NSString *)transactionNote __attribute__((objc_designated_initializer));
/// The from account.
@property (readonly, copy, atomic, nullable) INPaymentAccount *fromAccount;
/// The to account.
@property (readonly, copy, atomic, nullable) INPaymentAccount *toAccount;
/// The transaction amount.
@property (readonly, copy, atomic, nullable) INPaymentAmount *transactionAmount;
/// The transaction scheduled date.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *transactionScheduledDate;
/// The transaction note.
@property (readonly, copy, atomic, nullable) NSString *transactionNote;
@end

@class INTransferMoneyIntentResponse;

/// Something that can transfer money.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INTransferMoneyIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleTransferMoney:(nonnull INTransferMoneyIntent *)intent completion:(nonnull void (^)(INTransferMoneyIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmTransferMoney:(nonnull INTransferMoneyIntent *)intent completion:(nonnull void (^)(INTransferMoneyIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the from account, and calls the block with what the app makes of it.
- (void)resolveFromAccountForTransferMoney:(nonnull INTransferMoneyIntent *)intent withCompletion:(nonnull void (^)(INPaymentAccountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveFromAccount(for:with:)")));
/// Looks at the to account, and calls the block with what the app makes of it.
- (void)resolveToAccountForTransferMoney:(nonnull INTransferMoneyIntent *)intent withCompletion:(nonnull void (^)(INPaymentAccountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveToAccount(for:with:)")));
/// Looks at the transaction amount, and calls the block with what the app makes of it.
- (void)resolveTransactionAmountForTransferMoney:(nonnull INTransferMoneyIntent *)intent withCompletion:(nonnull void (^)(INPaymentAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionAmount(for:with:)")));
/// Looks at the transaction scheduled date, and calls the block with what the app makes of it.
- (void)resolveTransactionScheduledDateForTransferMoney:(nonnull INTransferMoneyIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionScheduledDate(for:with:)")));
/// Looks at the transaction note, and calls the block with what the app makes of it.
- (void)resolveTransactionNoteForTransferMoney:(nonnull INTransferMoneyIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionNote(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
