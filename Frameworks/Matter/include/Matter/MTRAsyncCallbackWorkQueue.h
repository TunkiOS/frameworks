#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

@class MTRAsyncCallbackQueueWorkItem;
typedef void (^MTRAsyncCallbackReadyHandler)(id _Nonnull __strong, NSUInteger);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.2), macos(13.0, 14.2), watchos(9.1, 10.2), tvos(16.1, 17.2))
@interface MTRAsyncCallbackWorkQueue : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithContext:(id _Nullable)context queue:(nonnull dispatch_queue_t)queue;
- (void)invalidate;
- (void)enqueueWorkItem:(nonnull MTRAsyncCallbackQueueWorkItem *)item;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.2), macos(13.0, 14.2), watchos(9.1, 10.2), tvos(16.1, 17.2))
@interface MTRAsyncCallbackQueueWorkItem : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithQueue:(nonnull dispatch_queue_t)queue;
@property (nonatomic, strong) MTRAsyncCallbackReadyHandler _Nonnull readyHandler;
@property (nonatomic, strong) dispatch_block_t _Nonnull cancelHandler;
- (void)endWork;
- (void)retryWork;
@end

#ifdef __cplusplus
}
#endif
