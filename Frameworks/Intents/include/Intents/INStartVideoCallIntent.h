#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INPerson;
@class INPersonResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface INStartVideoCallIntent : INIntent
- (nonnull instancetype)initWithContacts:(nullable NSArray<INPerson *> *)contacts __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *contacts;
@end

@class INStartVideoCallIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INStartVideoCallIntentHandling <NSObject>
- (void)handleStartVideoCall:(nonnull INStartVideoCallIntent *)intent completion:(nonnull void (^)(INStartVideoCallIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmStartVideoCall:(nonnull INStartVideoCallIntent *)intent completion:(nonnull void (^)(INStartVideoCallIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveContactsForStartVideoCall:(nonnull INStartVideoCallIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPersonResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveContacts(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
