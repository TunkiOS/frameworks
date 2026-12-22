#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INRadioType.h>

@class INDoubleResolutionResult;
@class INIntegerResolutionResult;
@class INRadioTypeResolutionResult;
@class INStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetRadioStationIntent : INIntent
- (nonnull instancetype)initWithRadioType:(INRadioType)radioType frequency:(nullable NSNumber *)frequency stationName:(nullable NSString *)stationName channel:(nullable NSString *)channel presetNumber:(nullable NSNumber *)presetNumber __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly, assign, atomic) INRadioType radioType;
@property (readonly, copy, atomic, nullable) NSNumber *frequency __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSString *stationName;
@property (readonly, copy, atomic, nullable) NSString *channel;
@property (readonly, copy, atomic, nullable) NSNumber *presetNumber __attribute__((swift_private));
@end

@class INSetRadioStationIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetRadioStationIntentHandling <NSObject>
- (void)handleSetRadioStation:(nonnull INSetRadioStationIntent *)intent completion:(nonnull void (^)(INSetRadioStationIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSetRadioStation:(nonnull INSetRadioStationIntent *)intent completion:(nonnull void (^)(INSetRadioStationIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveRadioTypeForSetRadioStation:(nonnull INSetRadioStationIntent *)intent withCompletion:(nonnull void (^)(INRadioTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRadioType(for:with:)")));
- (void)resolveFrequencyForSetRadioStation:(nonnull INSetRadioStationIntent *)intent withCompletion:(nonnull void (^)(INDoubleResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveFrequency(for:with:)")));
- (void)resolveStationNameForSetRadioStation:(nonnull INSetRadioStationIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveStationName(for:with:)")));
- (void)resolveChannelForSetRadioStation:(nonnull INSetRadioStationIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveChannel(for:with:)")));
- (void)resolvePresetNumberForSetRadioStation:(nonnull INSetRadioStationIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePresetNumber(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
