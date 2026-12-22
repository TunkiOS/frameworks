#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSpeakableStringResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedString:(nonnull INSpeakableString *)resolvedString __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithStringsToDisambiguate:(nonnull NSArray<INSpeakableString *> *)stringsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithStringToConfirm:(nullable INSpeakableString *)stringToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
