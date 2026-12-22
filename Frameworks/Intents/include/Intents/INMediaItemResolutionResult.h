#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INMediaItem;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), watchos(5.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaItemResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedMediaItem:(nonnull INMediaItem *)resolvedMediaItem __attribute__((swift_name("success(with:)")));
+ (nonnull NSArray<__kindof INMediaItemResolutionResult *> *)successesWithResolvedMediaItems:(nonnull NSArray<INMediaItem *> *)resolvedMediaItems __attribute__((swift_name("successes(with:)")));
+ (nonnull instancetype)disambiguationWithMediaItemsToDisambiguate:(nonnull NSArray<INMediaItem *> *)mediaItemsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithMediaItemToConfirm:(nullable INMediaItem *)mediaItemToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
