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

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INAddMediaIntent : INIntent
- (nonnull instancetype)initWithMediaItems:(nullable NSArray<INMediaItem *> *)mediaItems mediaSearch:(nullable INMediaSearch *)mediaSearch mediaDestination:(nullable INMediaDestination *)mediaDestination __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSArray<INMediaItem *> *mediaItems;
@property (readonly, copy, atomic, nullable) INMediaSearch *mediaSearch;
@property (readonly, copy, atomic, nullable) INMediaDestination *mediaDestination;
@end

@class INAddMediaIntentResponse;

API_AVAILABLE(ios(13.0), tvos(14.0), watchos(6.0)) API_UNAVAILABLE(macos)
@protocol INAddMediaIntentHandling <NSObject>
- (void)handleAddMedia:(nonnull INAddMediaIntent *)intent completion:(nonnull void (^)(INAddMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmAddMedia:(nonnull INAddMediaIntent *)intent completion:(nonnull void (^)(INAddMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveMediaItemsForAddMedia:(nonnull INAddMediaIntent *)intent withCompletion:(nonnull void (^)(NSArray<INAddMediaMediaItemResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveMediaItems(for:with:)")));
- (void)resolveMediaDestinationForAddMedia:(nonnull INAddMediaIntent *)intent withCompletion:(nonnull void (^)(INAddMediaMediaDestinationResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveMediaDestination(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
