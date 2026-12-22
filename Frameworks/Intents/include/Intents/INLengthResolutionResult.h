#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the length in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INLengthResolutionResult : INIntentResolutionResult
/// It is this length.
+ (nonnull instancetype)successWithResolvedLength:(nonnull NSMeasurement<NSUnitLength *> *)resolvedLength __attribute__((swift_name("success(with:)")));
/// It can be any of these lengths. The user is asked which.
+ (nonnull instancetype)disambiguationWithLengthsToDisambiguate:(nonnull NSArray<NSMeasurement<NSUnitLength *> *> *)lengthsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this length. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithLengthToConfirm:(nullable NSMeasurement<NSUnitLength *> *)lengthToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
