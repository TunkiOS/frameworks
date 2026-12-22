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

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INUpdateMediaAffinityIntent : INIntent
- (nonnull instancetype)initWithMediaItems:(nullable NSArray<INMediaItem *> *)mediaItems mediaSearch:(nullable INMediaSearch *)mediaSearch affinityType:(INMediaAffinityType)affinityType __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSArray<INMediaItem *> *mediaItems;
@property (readonly, copy, atomic, nullable) INMediaSearch *mediaSearch;
@property (readonly, assign, atomic) INMediaAffinityType affinityType;
@end

@class INUpdateMediaAffinityIntentResponse;

API_AVAILABLE(ios(13.0), tvos(14.0), watchos(6.0)) API_UNAVAILABLE(macos)
@protocol INUpdateMediaAffinityIntentHandling <NSObject>
- (void)handleUpdateMediaAffinity:(nonnull INUpdateMediaAffinityIntent *)intent completion:(nonnull void (^)(INUpdateMediaAffinityIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmUpdateMediaAffinity:(nonnull INUpdateMediaAffinityIntent *)intent completion:(nonnull void (^)(INUpdateMediaAffinityIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveMediaItemsForUpdateMediaAffinity:(nonnull INUpdateMediaAffinityIntent *)intent withCompletion:(nonnull void (^)(NSArray<INUpdateMediaAffinityMediaItemResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveMediaItems(for:with:)")));
- (void)resolveAffinityTypeForUpdateMediaAffinity:(nonnull INUpdateMediaAffinityIntent *)intent withCompletion:(nonnull void (^)(INMediaAffinityTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAffinityType(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
