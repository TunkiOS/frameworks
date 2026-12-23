#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class CLPlacemark;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the placemark in a request.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INPlacemarkResolutionResult : INIntentResolutionResult
/// It is this placemark.
+ (nonnull instancetype)successWithResolvedPlacemark:(nonnull CLPlacemark *)resolvedPlacemark __attribute__((swift_name("success(with:)")));
/// It can be any of these placemarks. The user is asked which.
+ (nonnull instancetype)disambiguationWithPlacemarksToDisambiguate:(nonnull NSArray<CLPlacemark *> *)placemarksToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this placemark. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithPlacemarkToConfirm:(nullable CLPlacemark *)placemarkToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
