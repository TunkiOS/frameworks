#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCarSignalOptions.h>

@class INCarSignalOptionsResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to activate car signal.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INActivateCarSignalIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithCarName:(nullable INSpeakableString *)carName signals:(INCarSignalOptions)signals __attribute__((objc_designated_initializer));
/// The car name.
@property (readonly, copy, atomic, nullable) INSpeakableString *carName;
/// The signals.
@property (readonly, assign, atomic) INCarSignalOptions signals;
@end

@class INActivateCarSignalIntentResponse;

/// Something that can activate car signal.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INActivateCarSignalIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleActivateCarSignal:(nonnull INActivateCarSignalIntent *)intent completion:(nonnull void (^)(INActivateCarSignalIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmActivateCarSignal:(nonnull INActivateCarSignalIntent *)intent completion:(nonnull void (^)(INActivateCarSignalIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the car name, and calls the block with what the app makes of it.
- (void)resolveCarNameForActivateCarSignal:(nonnull INActivateCarSignalIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)")));
/// Looks at the signals, and calls the block with what the app makes of it.
- (void)resolveSignalsForActivateCarSignal:(nonnull INActivateCarSignalIntent *)intent withCompletion:(nonnull void (^)(INCarSignalOptionsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveSignals(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
