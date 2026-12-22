#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INLengthResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedLength:(nonnull NSMeasurement<NSUnitLength *> *)resolvedLength __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithLengthsToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitLength *> *> *)lengthsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithLengthToConfirm:(nullable NSMeasurement<NSUnitLength *> *)lengthToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
