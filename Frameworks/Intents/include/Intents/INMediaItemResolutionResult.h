#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INMediaItem;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the media item in a request.
API_AVAILABLE(ios(12.0), watchos(5.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaItemResolutionResult : INIntentResolutionResult
/// It is this media item.
+ (nonnull instancetype)successWithResolvedMediaItem:(nonnull INMediaItem *)resolvedMediaItem __attribute__((swift_name("success(with:)")));
/// They are these media items.
+ (nonnull NSArray<__kindof INMediaItemResolutionResult *> *)successesWithResolvedMediaItems:(nonnull NSArray<INMediaItem *> *)resolvedMediaItems __attribute__((swift_name("successes(with:)")));
/// It can be any of these media items. The user is asked which.
+ (nonnull instancetype)disambiguationWithMediaItemsToDisambiguate:(nonnull NSArray<INMediaItem *> *)mediaItemsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this media item. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithMediaItemToConfirm:(nullable INMediaItem *)mediaItemToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif
