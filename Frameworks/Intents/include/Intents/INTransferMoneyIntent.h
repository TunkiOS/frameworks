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

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INTransferMoneyIntent : INIntent
- (nonnull instancetype)initWithFromAccount:(nullable INPaymentAccount *)fromAccount toAccount:(nullable INPaymentAccount *)toAccount transactionAmount:(nullable INPaymentAmount *)transactionAmount transactionScheduledDate:(nullable INDateComponentsRange *)transactionScheduledDate transactionNote:(nullable NSString *)transactionNote __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INPaymentAccount *fromAccount;
@property (readonly, copy, atomic, nullable) INPaymentAccount *toAccount;
@property (readonly, copy, atomic, nullable) INPaymentAmount *transactionAmount;
@property (readonly, copy, atomic, nullable) INDateComponentsRange *transactionScheduledDate;
@property (readonly, copy, atomic, nullable) NSString *transactionNote;
@end

@class INTransferMoneyIntentResponse;

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INTransferMoneyIntentHandling <NSObject>
- (void)handleTransferMoney:(nonnull INTransferMoneyIntent *)intent completion:(nonnull void (^)(INTransferMoneyIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmTransferMoney:(nonnull INTransferMoneyIntent *)intent completion:(nonnull void (^)(INTransferMoneyIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveFromAccountForTransferMoney:(nonnull INTransferMoneyIntent *)intent withCompletion:(nonnull void (^)(INPaymentAccountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveFromAccount(for:with:)")));
- (void)resolveToAccountForTransferMoney:(nonnull INTransferMoneyIntent *)intent withCompletion:(nonnull void (^)(INPaymentAccountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveToAccount(for:with:)")));
- (void)resolveTransactionAmountForTransferMoney:(nonnull INTransferMoneyIntent *)intent withCompletion:(nonnull void (^)(INPaymentAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionAmount(for:with:)")));
- (void)resolveTransactionScheduledDateForTransferMoney:(nonnull INTransferMoneyIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionScheduledDate(for:with:)")));
- (void)resolveTransactionNoteForTransferMoney:(nonnull INTransferMoneyIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTransactionNote(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
