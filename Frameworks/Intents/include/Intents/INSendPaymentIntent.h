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

/// A request to send payment.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSendPaymentIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithPayee:(nullable INPerson *)payee currencyAmount:(nullable INCurrencyAmount *)currencyAmount note:(nullable NSString *)note __attribute__((objc_designated_initializer));
/// The payee.
@property (readonly, copy, atomic, nullable) INPerson *payee;
/// The currency amount.
@property (readonly, copy, atomic, nullable) INCurrencyAmount *currencyAmount;
/// The note.
@property (readonly, copy, atomic, nullable) NSString *note;
@end

@class INSendPaymentIntentResponse;

/// Something that can send payment.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INSendPaymentIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSendPayment:(nonnull INSendPaymentIntent *)intent completion:(nonnull void (^)(INSendPaymentIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSendPayment:(nonnull INSendPaymentIntent *)intent completion:(nonnull void (^)(INSendPaymentIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the payee, and calls the block with what the app makes of it.
- (void)resolvePayeeForSendPayment:(nonnull INSendPaymentIntent *)intent withCompletion:(nonnull void (^)(INPersonResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePayee(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
/// Looks at the payee, and calls the block with what the app makes of it.
- (void)resolvePayeeForSendPayment:(nonnull INSendPaymentIntent *)intent completion:(nonnull void (^)(INSendPaymentPayeeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePayee(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
/// Looks at the currency amount, and calls the block with what the app makes of it.
- (void)resolveCurrencyAmountForSendPayment:(nonnull INSendPaymentIntent *)intent withCompletion:(nonnull void (^)(INCurrencyAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCurrencyAmount(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
/// Looks at the currency amount, and calls the block with what the app makes of it.
- (void)resolveCurrencyAmountForSendPayment:(nonnull INSendPaymentIntent *)intent completion:(nonnull void (^)(INSendPaymentCurrencyAmountResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCurrencyAmount(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
/// Looks at the note, and calls the block with what the app makes of it.
- (void)resolveNoteForSendPayment:(nonnull INSendPaymentIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveNote(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
