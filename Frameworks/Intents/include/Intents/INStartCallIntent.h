#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCallAudioRoute.h>
#import <Intents/INCallCapability.h>
#import <Intents/INCallDestinationType.h>
#import <Intents/INCallRecordType.h>

@class INCallCapabilityResolutionResult;
@class INCallDestinationTypeResolutionResult;
@class INCallRecord;
@class INCallRecordFilter;
@class INCallRecordResolutionResult;
@class INPerson;
@class INPersonResolutionResult;
@class INStartCallCallCapabilityResolutionResult;
@class INStartCallContactResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to start call.
API_AVAILABLE(ios(13.0), macos(12.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INStartCallIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithCallRecordFilter:(nullable INCallRecordFilter *)callRecordFilter callRecordToCallBack:(nullable INCallRecord *)callRecordToCallBack audioRoute:(INCallAudioRoute)audioRoute destinationType:(INCallDestinationType)destinationType contacts:(nullable NSArray<INPerson *> *)contacts callCapability:(INCallCapability)callCapability __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), watchos(7.0));
/// The call record filter.
@property (readonly, copy, atomic, nullable) INCallRecordFilter *callRecordFilter API_AVAILABLE(ios(14.0), watchos(7.0));
/// The call record to call back.
@property (readonly, copy, atomic, nullable) INCallRecord *callRecordToCallBack API_AVAILABLE(ios(14.0), watchos(7.0));
/// The audio route.
@property (readonly, assign, atomic) INCallAudioRoute audioRoute;
/// The destination type.
@property (readonly, assign, atomic) INCallDestinationType destinationType;
/// The contacts.
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *contacts;
/// The call capability.
@property (readonly, assign, atomic) INCallCapability callCapability;
@end

@class INStartCallIntentResponse;

/// Something that can start call.
API_AVAILABLE(ios(13.0), macos(12.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@protocol INStartCallIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleStartCall:(nonnull INStartCallIntent *)intent completion:(nonnull void (^)(INStartCallIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmStartCall:(nonnull INStartCallIntent *)intent completion:(nonnull void (^)(INStartCallIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the call record to call back, and calls the block with what the app makes of it.
- (void)resolveCallRecordToCallBackForStartCall:(nonnull INStartCallIntent *)intent withCompletion:(nonnull void (^)(INCallRecordResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCallRecordToCallBack(for:with:)"))) API_AVAILABLE(ios(14.0), watchos(7.0));
/// Looks at the destination type, and calls the block with what the app makes of it.
- (void)resolveDestinationTypeForStartCall:(nonnull INStartCallIntent *)intent withCompletion:(nonnull void (^)(INCallDestinationTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDestinationType(for:with:)")));
/// Looks at the contacts, and calls the block with what the app makes of it.
- (void)resolveContactsForStartCall:(nonnull INStartCallIntent *)intent withCompletion:(nonnull void (^)(NSArray<INStartCallContactResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveContacts(for:with:)")));
/// Looks at the call capability, and calls the block with what the app makes of it.
- (void)resolveCallCapabilityForStartCall:(nonnull INStartCallIntent *)intent withCompletion:(nonnull void (^)(INStartCallCallCapabilityResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCallCapability(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
