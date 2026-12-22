#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INTemperatureResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedTemperature:(nonnull NSMeasurement<NSUnitTemperature *> *)resolvedTemperature __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithTemperaturesToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitTemperature *> *> *)temperaturesToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithTemperatureToConfirm:(nullable NSMeasurement<NSUnitTemperature *> *)temperatureToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
