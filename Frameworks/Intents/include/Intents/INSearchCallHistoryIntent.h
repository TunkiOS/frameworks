#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCallCapabilityOptions.h>
#import <Intents/INCallRecordType.h>
#import <Intents/INCallRecordTypeOptions.h>

@class INBooleanResolutionResult;
@class INCallRecordTypeOptionsResolutionResult;
@class INCallRecordTypeResolutionResult;
@class INDateComponentsRange;
@class INDateComponentsRangeResolutionResult;
@class INPerson;
@class INPersonResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to search call history.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchCallHistoryIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithDateCreated:(nullable INDateComponentsRange *)dateCreated recipient:(nullable INPerson *)recipient callCapabilities:(INCallCapabilityOptions)callCapabilities callTypes:(INCallRecordTypeOptions)callTypes unseen:(nullable NSNumber *)unseen __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(11.0), watchos(4.0), macos(10.13));
/// When it was.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dateCreated;
/// The recipient.
@property (readonly, copy, atomic, nullable) INPerson *recipient;
/// The call capabilities.
@property (readonly, assign, atomic) INCallCapabilityOptions callCapabilities;
/// The call types.
@property (readonly, assign, atomic) INCallRecordTypeOptions callTypes API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
/// Whether the user hasn't seen it.
@property (readonly, copy, atomic, nullable) NSNumber *unseen __attribute__((swift_private)) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@end

@class INSearchCallHistoryIntentResponse;

/// Something that can search call history.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSearchCallHistoryIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent completion:(nonnull void (^)(INSearchCallHistoryIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent completion:(nonnull void (^)(INSearchCallHistoryIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the call type, and calls the block with what the app makes of it.
- (void)resolveCallTypeForSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent withCompletion:(nonnull void (^)(INCallRecordTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCallType(for:with:)")));
/// Looks at the date created, and calls the block with what the app makes of it.
- (void)resolveDateCreatedForSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDateCreated(for:with:)")));
/// Looks at the recipient, and calls the block with what the app makes of it.
- (void)resolveRecipientForSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent withCompletion:(nonnull void (^)(INPersonResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRecipient(for:with:)")));
/// Looks at the call types, and calls the block with what the app makes of it.
- (void)resolveCallTypesForSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent withCompletion:(nonnull void (^)(INCallRecordTypeOptionsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCallTypes(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
/// Looks at the unseen, and calls the block with what the app makes of it.
- (void)resolveUnseenForSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveUnseen(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
