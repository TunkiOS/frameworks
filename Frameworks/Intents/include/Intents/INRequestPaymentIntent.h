#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INCurrencyAmount;
@class INCurrencyAmountResolutionResult;
@class INPerson;
@class INPersonResolutionResult;
@class INRequestPaymentCurrencyAmountResolutionResult;
@class INRequestPaymentPayerResolutionResult;
@class INStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INRequestPaymentIntent : INIntent
- (nonnull instancetype)initWithPayer:(nullable INPerson *)payer currencyAmount:(nullable INCurrencyAmount *)currencyAmount note:(nullable NSString *)note __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INPerson *payer;
@property (readonly, copy, atomic, nullable) INCurrencyAmount *currencyAmount;
@property (readonly, copy, atomic, nullable) NSString *note;
@end

@class INRequestPaymentIntentResponse;

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INRequestPaymentIntentHandling <NSObject>
- (void)handleRequestPayment:(nonnull INRequestPaymentIntent *)intent completion:(nonnull void (^)(INRequestPaymentIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmRequestPayment:(nonnull INRequestPaymentIntent *)intent completion:(nonnull void (^)(INRequestPaymentIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolvePayerForRequestPayment:(nonnull INRequestPaymentIntent *)intent withCompletion:(nonnull void (^)(INPersonResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePayer(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
- (void)resolvePayerForRequestPayment:(nonnull INRequestPaymentIntent *)intent completion:(nonnull void (^)(INRequestPaymentPayerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePayer(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
- (void)resolveCurrencyAmountForRequestPayment:(nonnull INRequestPaymentIntent *)intent withCompletion:(nonnull void (^)(INCurrencyAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCurrencyAmount(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
- (void)resolveCurrencyAmountForRequestPayment:(nonnull INRequestPaymentIntent *)intent completion:(nonnull void (^)(INRequestPaymentCurrencyAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCurrencyAmount(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
- (void)resolveNoteForRequestPayment:(nonnull INRequestPaymentIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveNote(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
