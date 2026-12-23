#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INPerson;
@class INPersonResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to start video call.
API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface INStartVideoCallIntent : INIntent
/// Makes one with its contacts.
- (nonnull instancetype)initWithContacts:(nullable NSArray<INPerson *> *)contacts __attribute__((objc_designated_initializer));
/// The contacts.
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *contacts;
@end

@class INStartVideoCallIntentResponse;

/// Something that can start video call.
API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INStartVideoCallIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleStartVideoCall:(nonnull INStartVideoCallIntent *)intent completion:(nonnull void (^)(INStartVideoCallIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmStartVideoCall:(nonnull INStartVideoCallIntent *)intent completion:(nonnull void (^)(INStartVideoCallIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the contacts, and calls the block with what the app makes of it.
- (void)resolveContactsForStartVideoCall:(nonnull INStartVideoCallIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPersonResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveContacts(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
