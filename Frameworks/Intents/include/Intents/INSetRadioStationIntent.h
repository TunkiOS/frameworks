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

/// A request to set radio station.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetRadioStationIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithRadioType:(INRadioType)radioType frequency:(nullable NSNumber *)frequency stationName:(nullable NSString *)stationName channel:(nullable NSString *)channel presetNumber:(nullable NSNumber *)presetNumber __attribute__((objc_designated_initializer)) __attribute__((swift_private));
/// The radio type.
@property (readonly, assign, atomic) INRadioType radioType;
/// The frequency.
@property (readonly, copy, atomic, nullable) NSNumber *frequency __attribute__((swift_private));
/// The station name.
@property (readonly, copy, atomic, nullable) NSString *stationName;
/// The channel.
@property (readonly, copy, atomic, nullable) NSString *channel;
/// The preset number.
@property (readonly, copy, atomic, nullable) NSNumber *presetNumber __attribute__((swift_private));
@end

@class INSetRadioStationIntentResponse;

/// Something that can set radio station.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetRadioStationIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSetRadioStation:(nonnull INSetRadioStationIntent *)intent completion:(nonnull void (^)(INSetRadioStationIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSetRadioStation:(nonnull INSetRadioStationIntent *)intent completion:(nonnull void (^)(INSetRadioStationIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the radio type, and calls the block with what the app makes of it.
- (void)resolveRadioTypeForSetRadioStation:(nonnull INSetRadioStationIntent *)intent withCompletion:(nonnull void (^)(INRadioTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRadioType(for:with:)")));
/// Looks at the frequency, and calls the block with what the app makes of it.
- (void)resolveFrequencyForSetRadioStation:(nonnull INSetRadioStationIntent *)intent withCompletion:(nonnull void (^)(INDoubleResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveFrequency(for:with:)")));
/// Looks at the station name, and calls the block with what the app makes of it.
- (void)resolveStationNameForSetRadioStation:(nonnull INSetRadioStationIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveStationName(for:with:)")));
/// Looks at the channel, and calls the block with what the app makes of it.
- (void)resolveChannelForSetRadioStation:(nonnull INSetRadioStationIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveChannel(for:with:)")));
/// Looks at the preset number, and calls the block with what the app makes of it.
- (void)resolvePresetNumberForSetRadioStation:(nonnull INSetRadioStationIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePresetNumber(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
