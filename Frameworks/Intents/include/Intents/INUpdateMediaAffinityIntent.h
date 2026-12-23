#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INMediaAffinityType.h>

@class INMediaAffinityTypeResolutionResult;
@class INMediaItem;
@class INMediaItemResolutionResult;
@class INMediaSearch;
@class INUpdateMediaAffinityMediaItemResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to update media affinity.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INUpdateMediaAffinityIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithMediaItems:(nullable NSArray<INMediaItem *> *)mediaItems mediaSearch:(nullable INMediaSearch *)mediaSearch affinityType:(INMediaAffinityType)affinityType __attribute__((objc_designated_initializer));
/// The media items.
@property (readonly, copy, atomic, nullable) NSArray<INMediaItem *> *mediaItems;
/// The media search.
@property (readonly, copy, atomic, nullable) INMediaSearch *mediaSearch;
/// The affinity type.
@property (readonly, assign, atomic) INMediaAffinityType affinityType;
@end

@class INUpdateMediaAffinityIntentResponse;

/// Something that can update media affinity.
API_AVAILABLE(ios(13.0), tvos(14.0), watchos(6.0)) API_UNAVAILABLE(macos)
@protocol INUpdateMediaAffinityIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleUpdateMediaAffinity:(nonnull INUpdateMediaAffinityIntent *)intent completion:(nonnull void (^)(INUpdateMediaAffinityIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmUpdateMediaAffinity:(nonnull INUpdateMediaAffinityIntent *)intent completion:(nonnull void (^)(INUpdateMediaAffinityIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the media items, and calls the block with what the app makes of it.
- (void)resolveMediaItemsForUpdateMediaAffinity:(nonnull INUpdateMediaAffinityIntent *)intent withCompletion:(nonnull void (^)(NSArray<INUpdateMediaAffinityMediaItemResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveMediaItems(for:with:)")));
/// Looks at the affinity type, and calls the block with what the app makes of it.
- (void)resolveAffinityTypeForUpdateMediaAffinity:(nonnull INUpdateMediaAffinityIntent *)intent withCompletion:(nonnull void (^)(INMediaAffinityTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAffinityType(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
