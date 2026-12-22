#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INURLResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedURL:(nonnull NSURL *)resolvedURL __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithURLsToDisambiguate:(nonnull NSArray<NSURL *> *)urlsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithURLToConfirm:(nullable NSURL *)urlToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
