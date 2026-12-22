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

API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForBillsIntent : INIntent
- (nonnull instancetype)initWithBillPayee:(nullable INBillPayee *)billPayee paymentDateRange:(nullable INDateComponentsRange *)paymentDateRange billType:(INBillType)billType status:(INPaymentStatus)status dueDateRange:(nullable INDateComponentsRange *)dueDateRange __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INBillPayee *billPayee;
@property (readonly, copy, atomic, nullable) INDateComponentsRange *paymentDateRange;
@property (readonly, assign, atomic) INBillType billType;
@property (readonly, assign, atomic) INPaymentStatus status;
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dueDateRange;
@end

@class INSearchForBillsIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSearchForBillsIntentHandling <NSObject>
- (void)handleSearchForBills:(nonnull INSearchForBillsIntent *)intent completion:(nonnull void (^)(INSearchForBillsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSearchForBills:(nonnull INSearchForBillsIntent *)intent completion:(nonnull void (^)(INSearchForBillsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveBillPayeeForSearchForBills:(nonnull INSearchForBillsIntent *)intent withCompletion:(nonnull void (^)(INBillPayeeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveBillPayee(for:with:)")));
- (void)resolvePaymentDateRangeForSearchForBills:(nonnull INSearchForBillsIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePaymentDateRange(for:with:)")));
- (void)resolveBillTypeForSearchForBills:(nonnull INSearchForBillsIntent *)intent withCompletion:(nonnull void (^)(INBillTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveBillType(for:with:)")));
- (void)resolveStatusForSearchForBills:(nonnull INSearchForBillsIntent *)intent withCompletion:(nonnull void (^)(INPaymentStatusResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveStatus(for:with:)")));
- (void)resolveDueDateRangeForSearchForBills:(nonnull INSearchForBillsIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDueDateRange(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
