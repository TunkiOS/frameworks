#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INCurrencyAmount;
@class INCurrencyAmountResolutionResult;
@class INPerson;
@class INPersonResolutionResult;
@class INSendPaymentCurrencyAmountResolutionResult;
@class INSendPaymentPayeeResolutionResult;
@class INStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSendPaymentIntent : INIntent
- (nonnull instancetype)initWithPayee:(nullable INPerson *)payee currencyAmount:(nullable INCurrencyAmount *)currencyAmount note:(nullable NSString *)note __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INPerson *payee;
@property (readonly, copy, atomic, nullable) INCurrencyAmount *currencyAmount;
@property (readonly, copy, atomic, nullable) NSString *note;
@end

@class INSendPaymentIntentResponse;

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INSendPaymentIntentHandling <NSObject>
- (void)handleSendPayment:(nonnull INSendPaymentIntent *)intent completion:(nonnull void (^)(INSendPaymentIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSendPayment:(nonnull INSendPaymentIntent *)intent completion:(nonnull void (^)(INSendPaymentIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolvePayeeForSendPayment:(nonnull INSendPaymentIntent *)intent withCompletion:(nonnull void (^)(INPersonResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePayee(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
- (void)resolvePayeeForSendPayment:(nonnull INSendPaymentIntent *)intent completion:(nonnull void (^)(INSendPaymentPayeeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePayee(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
- (void)resolveCurrencyAmountForSendPayment:(nonnull INSendPaymentIntent *)intent withCompletion:(nonnull void (^)(INCurrencyAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCurrencyAmount(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
- (void)resolveCurrencyAmountForSendPayment:(nonnull INSendPaymentIntent *)intent completion:(nonnull void (^)(INSendPaymentCurrencyAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCurrencyAmount(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
- (void)resolveNoteForSendPayment:(nonnull INSendPaymentIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveNote(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
