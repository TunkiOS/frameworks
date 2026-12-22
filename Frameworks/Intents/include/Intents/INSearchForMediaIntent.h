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

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INSearchForMediaIntent : INIntent
- (nonnull instancetype)initWithMediaItems:(nullable NSArray<INMediaItem *> *)mediaItems mediaSearch:(nullable INMediaSearch *)mediaSearch __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSArray<INMediaItem *> *mediaItems;
@property (readonly, copy, atomic, nullable) INMediaSearch *mediaSearch;
@end

@class INSearchForMediaIntentResponse;

API_AVAILABLE(ios(13.0), tvos(14.0), watchos(6.0)) API_UNAVAILABLE(macos)
@protocol INSearchForMediaIntentHandling <NSObject>
- (void)handleSearchForMedia:(nonnull INSearchForMediaIntent *)intent completion:(nonnull void (^)(INSearchForMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSearchForMedia:(nonnull INSearchForMediaIntent *)intent completion:(nonnull void (^)(INSearchForMediaIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveMediaItemsForSearchForMedia:(nonnull INSearchForMediaIntent *)intent withCompletion:(nonnull void (^)(NSArray<INSearchForMediaMediaItemResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveMediaItems(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
