#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the speakable string in a request.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSpeakableStringResolutionResult : INIntentResolutionResult
/// It is this string.
+ (nonnull instancetype)successWithResolvedString:(nonnull INSpeakableString *)resolvedString __attribute__((swift_name("success(with:)")));
/// It can be any of these strings. The user is asked which.
+ (nonnull instancetype)disambiguationWithStringsToDisambiguate:(nonnull NSArray<INSpeakableString *> *)stringsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this string. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithStringToConfirm:(nullable INSpeakableString *)stringToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
