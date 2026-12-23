#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the URL in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INURLResolutionResult : INIntentResolutionResult
/// It is this URL.
+ (nonnull instancetype)successWithResolvedURL:(nonnull NSURL *)resolvedURL __attribute__((swift_name("success(with:)")));
/// It can be any of these UR ls. The user is asked which.
+ (nonnull instancetype)disambiguationWithURLsToDisambiguate:(nonnull NSArray<NSURL *> *)urlsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this URL. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithURLToConfirm:(nullable NSURL *)urlToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
