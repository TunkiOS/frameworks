#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the volume in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INVolumeResolutionResult : INIntentResolutionResult
/// It is this volume.
+ (nonnull instancetype)successWithResolvedVolume:(nonnull NSMeasurement<NSUnitVolume *> *)resolvedVolume __attribute__((swift_name("success(with:)")));
/// It can be any of these volume. The user is asked which.
+ (nonnull instancetype)disambiguationWithVolumeToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitVolume *> *> *)volumeToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this volume. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithVolumeToConfirm:(nullable NSMeasurement<NSUnitVolume *> *)volumeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
