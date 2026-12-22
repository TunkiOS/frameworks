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

API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchCallHistoryIntent : INIntent
- (nonnull instancetype)initWithDateCreated:(nullable INDateComponentsRange *)dateCreated recipient:(nullable INPerson *)recipient callCapabilities:(INCallCapabilityOptions)callCapabilities callTypes:(INCallRecordTypeOptions)callTypes unseen:(nullable NSNumber *)unseen __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(11.0), watchos(4.0), macos(10.13));
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dateCreated;
@property (readonly, copy, atomic, nullable) INPerson *recipient;
@property (readonly, assign, atomic) INCallCapabilityOptions callCapabilities;
@property (readonly, assign, atomic) INCallRecordTypeOptions callTypes API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@property (readonly, copy, atomic, nullable) NSNumber *unseen __attribute__((swift_private)) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@end

@class INSearchCallHistoryIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSearchCallHistoryIntentHandling <NSObject>
- (void)handleSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent completion:(nonnull void (^)(INSearchCallHistoryIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent completion:(nonnull void (^)(INSearchCallHistoryIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveCallTypeForSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent withCompletion:(nonnull void (^)(INCallRecordTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCallType(for:with:)")));
- (void)resolveDateCreatedForSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDateCreated(for:with:)")));
- (void)resolveRecipientForSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent withCompletion:(nonnull void (^)(INPersonResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRecipient(for:with:)")));
- (void)resolveCallTypesForSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent withCompletion:(nonnull void (^)(INCallRecordTypeOptionsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCallTypes(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
- (void)resolveUnseenForSearchCallHistory:(nonnull INSearchCallHistoryIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveUnseen(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
