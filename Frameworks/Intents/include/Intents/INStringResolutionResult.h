#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INStringResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedString:(nonnull NSString *)resolvedString __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithStringsToDisambiguate:(nonnull NSArray<NSString *> *)stringsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithStringToConfirm:(nullable NSString *)stringToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
