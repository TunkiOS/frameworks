#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INBillType.h>
#import <Intents/INPaymentStatus.h>

@class INBillPayee;
@class INBillPayeeResolutionResult;
@class INBillTypeResolutionResult;
@class INDateComponentsRange;
@class INDateComponentsRangeResolutionResult;
@class INPaymentStatusResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to search for bills.
API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForBillsIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithBillPayee:(nullable INBillPayee *)billPayee paymentDateRange:(nullable INDateComponentsRange *)paymentDateRange billType:(INBillType)billType status:(INPaymentStatus)status dueDateRange:(nullable INDateComponentsRange *)dueDateRange __attribute__((objc_designated_initializer));
/// The bill payee.
@property (readonly, copy, atomic, nullable) INBillPayee *billPayee;
/// The payment date range.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *paymentDateRange;
/// The bill type.
@property (readonly, assign, atomic) INBillType billType;
/// How it is.
@property (readonly, assign, atomic) INPaymentStatus status;
/// The due date range.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dueDateRange;
@end

@class INSearchForBillsIntentResponse;

/// Something that can search for bills.
API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSearchForBillsIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSearchForBills:(nonnull INSearchForBillsIntent *)intent completion:(nonnull void (^)(INSearchForBillsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSearchForBills:(nonnull INSearchForBillsIntent *)intent completion:(nonnull void (^)(INSearchForBillsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the bill payee, and calls the block with what the app makes of it.
- (void)resolveBillPayeeForSearchForBills:(nonnull INSearchForBillsIntent *)intent withCompletion:(nonnull void (^)(INBillPayeeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveBillPayee(for:with:)")));
/// Looks at the payment date range, and calls the block with what the app makes of it.
- (void)resolvePaymentDateRangeForSearchForBills:(nonnull INSearchForBillsIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePaymentDateRange(for:with:)")));
/// Looks at the bill type, and calls the block with what the app makes of it.
- (void)resolveBillTypeForSearchForBills:(nonnull INSearchForBillsIntent *)intent withCompletion:(nonnull void (^)(INBillTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveBillType(for:with:)")));
/// Looks at the status, and calls the block with what the app makes of it.
- (void)resolveStatusForSearchForBills:(nonnull INSearchForBillsIntent *)intent withCompletion:(nonnull void (^)(INPaymentStatusResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveStatus(for:with:)")));
/// Looks at the due date range, and calls the block with what the app makes of it.
- (void)resolveDueDateRangeForSearchForBills:(nonnull INSearchForBillsIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDueDateRange(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
