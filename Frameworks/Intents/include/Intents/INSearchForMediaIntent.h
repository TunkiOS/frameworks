#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INMediaItem;
@class INMediaItemResolutionResult;
@class INMediaSearch;
@class INSearchForMediaMediaItemResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to search for media.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INSearchForMediaIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithMediaItems:(nullable NSArray<INMediaItem *> *)mediaItems mediaSearch:(nullable INMediaSearch *)mediaSearch __attribute__((objc_designated_initializer));
/// The media items.
@property (readonly, copy, atomic, nullable) NSArray<INMediaItem *> *mediaItems;
/// The media search.
@property (readonly, copy, atomic, nullable) INMediaSearch *mediaSearch;
@end

@class INSearchForMediaIntentResponse;

/// Something that can search for media.
API_AVAILABLE(ios(13.0), tvos(14.0), watchos(6.0)) API_UNAVAILABLE(macos)
@protocol INSearchForMediaIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSearchForMedia:(nonnull INSearchForMediaIntent *)intent completion:(nonnull void (^)(INSearchForMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSearchForMedia:(nonnull INSearchForMediaIntent *)intent completion:(nonnull void (^)(INSearchForMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the media items, and calls the block with what the app makes of it.
- (void)resolveMediaItemsForSearchForMedia:(nonnull INSearchForMediaIntent *)intent withCompletion:(nonnull void (^)(NSArray<INSearchForMediaMediaItemResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveMediaItems(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
