#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INAddMediaMediaDestinationResolutionResult;
@class INAddMediaMediaItemResolutionResult;
@class INMediaDestination;
@class INMediaDestinationResolutionResult;
@class INMediaItem;
@class INMediaItemResolutionResult;
@class INMediaSearch;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to add media.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INAddMediaIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithMediaItems:(nullable NSArray<INMediaItem *> *)mediaItems mediaSearch:(nullable INMediaSearch *)mediaSearch mediaDestination:(nullable INMediaDestination *)mediaDestination __attribute__((objc_designated_initializer));
/// The media items.
@property (readonly, copy, atomic, nullable) NSArray<INMediaItem *> *mediaItems;
/// The media search.
@property (readonly, copy, atomic, nullable) INMediaSearch *mediaSearch;
/// The media destination.
@property (readonly, copy, atomic, nullable) INMediaDestination *mediaDestination;
@end

@class INAddMediaIntentResponse;

/// Something that can add media.
API_AVAILABLE(ios(13.0), tvos(14.0), watchos(6.0)) API_UNAVAILABLE(macos)
@protocol INAddMediaIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleAddMedia:(nonnull INAddMediaIntent *)intent completion:(nonnull void (^)(INAddMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmAddMedia:(nonnull INAddMediaIntent *)intent completion:(nonnull void (^)(INAddMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the media items, and calls the block with what the app makes of it.
- (void)resolveMediaItemsForAddMedia:(nonnull INAddMediaIntent *)intent withCompletion:(nonnull void (^)(NSArray<INAddMediaMediaItemResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveMediaItems(for:with:)")));
/// Looks at the media destination, and calls the block with what the app makes of it.
- (void)resolveMediaDestinationForAddMedia:(nonnull INAddMediaIntent *)intent withCompletion:(nonnull void (^)(INAddMediaMediaDestinationResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveMediaDestination(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
