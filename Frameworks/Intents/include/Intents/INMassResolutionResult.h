#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the mass in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INMassResolutionResult : INIntentResolutionResult
/// It is this mass.
+ (nonnull instancetype)successWithResolvedMass:(nonnull NSMeasurement<NSUnitMass *> *)resolvedMass __attribute__((swift_name("success(with:)")));
/// It can be any of these mass. The user is asked which.
+ (nonnull instancetype)disambiguationWithMassToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitMass *> *> *)massToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this mass. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithMassToConfirm:(nullable NSMeasurement<NSUnitMass *> *)massToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
