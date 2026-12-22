#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INSpeedResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedSpeed:(nonnull NSMeasurement<NSUnitSpeed *> *)resolvedSpeed __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithSpeedToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitSpeed *> *> *)speedToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithSpeedToConfirm:(nullable NSMeasurement<NSUnitSpeed *> *)speedToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
