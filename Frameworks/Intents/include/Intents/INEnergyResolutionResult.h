#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the energy in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INEnergyResolutionResult : INIntentResolutionResult
/// It is this energy.
+ (nonnull instancetype)successWithResolvedEnergy:(nonnull NSMeasurement<NSUnitEnergy *> *)resolvedEnergy __attribute__((swift_name("success(with:)")));
/// It can be any of these energy. The user is asked which.
+ (nonnull instancetype)disambiguationWithEnergyToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitEnergy *> *> *)energyToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this energy. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithEnergyToConfirm:(nullable NSMeasurement<NSUnitEnergy *> *)energyToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
