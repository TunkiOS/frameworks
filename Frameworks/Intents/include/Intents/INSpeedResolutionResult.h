#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the speed in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INSpeedResolutionResult : INIntentResolutionResult
/// It is this speed.
+ (nonnull instancetype)successWithResolvedSpeed:(nonnull NSMeasurement<NSUnitSpeed *> *)resolvedSpeed __attribute__((swift_name("success(with:)")));
/// It can be any of these speed. The user is asked which.
+ (nonnull instancetype)disambiguationWithSpeedToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitSpeed *> *> *)speedToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this speed. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithSpeedToConfirm:(nullable NSMeasurement<NSUnitSpeed *> *)speedToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
