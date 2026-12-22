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

API_AVAILABLE(ios(13.0), macos(12.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INStartCallIntent : INIntent
- (nonnull instancetype)initWithCallRecordFilter:(nullable INCallRecordFilter *)callRecordFilter callRecordToCallBack:(nullable INCallRecord *)callRecordToCallBack audioRoute:(INCallAudioRoute)audioRoute destinationType:(INCallDestinationType)destinationType contacts:(nullable NSArray<INPerson *> *)contacts callCapability:(INCallCapability)callCapability __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readonly, copy, atomic, nullable) INCallRecordFilter *callRecordFilter API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readonly, copy, atomic, nullable) INCallRecord *callRecordToCallBack API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readonly, assign, atomic) INCallAudioRoute audioRoute;
@property (readonly, assign, atomic) INCallDestinationType destinationType;
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *contacts;
@property (readonly, assign, atomic) INCallCapability callCapability;
@end

@class INStartCallIntentResponse;

API_AVAILABLE(ios(13.0), macos(12.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@protocol INStartCallIntentHandling <NSObject>
- (void)handleStartCall:(nonnull INStartCallIntent *)intent completion:(nonnull void (^)(INStartCallIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmStartCall:(nonnull INStartCallIntent *)intent completion:(nonnull void (^)(INStartCallIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveCallRecordToCallBackForStartCall:(nonnull INStartCallIntent *)intent withCompletion:(nonnull void (^)(INCallRecordResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCallRecordToCallBack(for:with:)"))) API_AVAILABLE(ios(14.0), watchos(7.0));
- (void)resolveDestinationTypeForStartCall:(nonnull INStartCallIntent *)intent withCompletion:(nonnull void (^)(INCallDestinationTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDestinationType(for:with:)")));
- (void)resolveContactsForStartCall:(nonnull INStartCallIntent *)intent withCompletion:(nonnull void (^)(NSArray<INStartCallContactResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveContacts(for:with:)")));
- (void)resolveCallCapabilityForStartCall:(nonnull INStartCallIntent *)intent withCompletion:(nonnull void (^)(INStartCallCallCapabilityResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCallCapability(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
