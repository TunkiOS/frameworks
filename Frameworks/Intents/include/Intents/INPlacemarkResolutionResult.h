#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class CLPlacemark;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INPlacemarkResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedPlacemark:(nonnull CLPlacemark *)resolvedPlacemark __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithPlacemarksToDisambiguate:(nonnull NSArray<CLPlacemark *> *)placemarksToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithPlacemarkToConfirm:(nullable CLPlacemark *)placemarkToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
