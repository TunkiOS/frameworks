#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCallDestinationType.h>

@class INCallDestinationTypeResolutionResult;
@class INPerson;
@class INPersonResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos)
@interface INStartAudioCallIntent : INIntent
- (nonnull instancetype)initWithDestinationType:(INCallDestinationType)destinationType contacts:(nullable NSArray<INPerson *> *)contacts __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(11.0), watchos(4.0), macos(10.13));
@property (readonly, assign, atomic) INCallDestinationType destinationType API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *contacts;
@end

@class INStartAudioCallIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos)
@protocol INStartAudioCallIntentHandling <NSObject>
- (void)handleStartAudioCall:(nonnull INStartAudioCallIntent *)intent completion:(nonnull void (^)(INStartAudioCallIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmStartAudioCall:(nonnull INStartAudioCallIntent *)intent completion:(nonnull void (^)(INStartAudioCallIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveDestinationTypeForStartAudioCall:(nonnull INStartAudioCallIntent *)intent withCompletion:(nonnull void (^)(INCallDestinationTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDestinationType(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
- (void)resolveContactsForStartAudioCall:(nonnull INStartAudioCallIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPersonResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveContacts(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
