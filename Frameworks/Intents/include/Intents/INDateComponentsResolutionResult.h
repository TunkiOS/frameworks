#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INDateComponentsResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedDateComponents:(nonnull NSDateComponents *)resolvedDateComponents __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithDateComponentsToDisambiguate:(nonnull NSArray<NSDateComponents *> *)dateComponentsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithDateComponentsToConfirm:(nullable NSDateComponents *)dateComponentsToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
