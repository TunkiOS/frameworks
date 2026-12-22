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

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INActivateCarSignalIntent : INIntent
- (nonnull instancetype)initWithCarName:(nullable INSpeakableString *)carName signals:(INCarSignalOptions)signals __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INSpeakableString *carName;
@property (readonly, assign, atomic) INCarSignalOptions signals;
@end

@class INActivateCarSignalIntentResponse;

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INActivateCarSignalIntentHandling <NSObject>
- (void)handleActivateCarSignal:(nonnull INActivateCarSignalIntent *)intent completion:(nonnull void (^)(INActivateCarSignalIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmActivateCarSignal:(nonnull INActivateCarSignalIntent *)intent completion:(nonnull void (^)(INActivateCarSignalIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveCarNameForActivateCarSignal:(nonnull INActivateCarSignalIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)")));
- (void)resolveSignalsForActivateCarSignal:(nonnull INActivateCarSignalIntent *)intent withCompletion:(nonnull void (^)(INCarSignalOptionsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveSignals(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
