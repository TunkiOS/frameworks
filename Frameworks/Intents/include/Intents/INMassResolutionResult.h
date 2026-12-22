#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INMassResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedMass:(nonnull NSMeasurement<NSUnitMass *> *)resolvedMass __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithMassToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitMass *> *> *)massToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithMassToConfirm:(nullable NSMeasurement<NSUnitMass *> *)massToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
