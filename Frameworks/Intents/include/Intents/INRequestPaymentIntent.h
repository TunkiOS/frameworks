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

/// A request to request payment.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INRequestPaymentIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithPayer:(nullable INPerson *)payer currencyAmount:(nullable INCurrencyAmount *)currencyAmount note:(nullable NSString *)note __attribute__((objc_designated_initializer));
/// The payer.
@property (readonly, copy, atomic, nullable) INPerson *payer;
/// The currency amount.
@property (readonly, copy, atomic, nullable) INCurrencyAmount *currencyAmount;
/// The note.
@property (readonly, copy, atomic, nullable) NSString *note;
@end

@class INRequestPaymentIntentResponse;

/// Something that can request payment.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INRequestPaymentIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleRequestPayment:(nonnull INRequestPaymentIntent *)intent completion:(nonnull void (^)(INRequestPaymentIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmRequestPayment:(nonnull INRequestPaymentIntent *)intent completion:(nonnull void (^)(INRequestPaymentIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the payer, and calls the block with what the app makes of it.
- (void)resolvePayerForRequestPayment:(nonnull INRequestPaymentIntent *)intent withCompletion:(nonnull void (^)(INPersonResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePayer(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
/// Looks at the payer, and calls the block with what the app makes of it.
- (void)resolvePayerForRequestPayment:(nonnull INRequestPaymentIntent *)intent completion:(nonnull void (^)(INRequestPaymentPayerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePayer(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
/// Looks at the currency amount, and calls the block with what the app makes of it.
- (void)resolveCurrencyAmountForRequestPayment:(nonnull INRequestPaymentIntent *)intent withCompletion:(nonnull void (^)(INCurrencyAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCurrencyAmount(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
/// Looks at the currency amount, and calls the block with what the app makes of it.
- (void)resolveCurrencyAmountForRequestPayment:(nonnull INRequestPaymentIntent *)intent completion:(nonnull void (^)(INRequestPaymentCurrencyAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCurrencyAmount(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
/// Looks at the note, and calls the block with what the app makes of it.
- (void)resolveNoteForRequestPayment:(nonnull INRequestPaymentIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveNote(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
