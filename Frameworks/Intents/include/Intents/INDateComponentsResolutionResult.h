#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the date components in a request.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INDateComponentsResolutionResult : INIntentResolutionResult
/// It is this date components.
+ (nonnull instancetype)successWithResolvedDateComponents:(nonnull NSDateComponents *)resolvedDateComponents __attribute__((swift_name("success(with:)")));
/// It can be any of these date components. The user is asked which.
+ (nonnull instancetype)disambiguationWithDateComponentsToDisambiguate:(nonnull NSArray<NSDateComponents *> *)dateComponentsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this date components. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithDateComponentsToConfirm:(nullable NSDateComponents *)dateComponentsToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
