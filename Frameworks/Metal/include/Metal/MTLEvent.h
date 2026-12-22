#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), macos(10.14))
@protocol MTLEvent <NSObject>
@property (readonly, nullable) id<MTLDevice> device;
@property (copy, atomic, nullable) NSString *label;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14), ios(12.0))
@interface MTLSharedEventListener : NSObject
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDispatchQueue:(nonnull dispatch_queue_t)dispatchQueue __attribute__((objc_designated_initializer));
@property (readonly, nonnull) dispatch_queue_t dispatchQueue;
+ (nonnull MTLSharedEventListener *)sharedListener API_AVAILABLE(macos(26.0), ios(26.0));
@end

@class MTLSharedEventHandle;
@protocol MTLSharedEvent;
typedef void (^MTLSharedEventNotificationBlock)(id<MTLSharedEvent> _Nonnull __strong, uint64_t);

API_AVAILABLE(ios(12.0), macos(10.14))
@protocol MTLSharedEvent <MTLEvent>
- (void)notifyListener:(nonnull MTLSharedEventListener *)listener atValue:(uint64_t)value block:(nonnull MTLSharedEventNotificationBlock)block;
- (nonnull MTLSharedEventHandle *)newSharedEventHandle;
- (BOOL)waitUntilSignaledValue:(uint64_t)value timeoutMS:(uint64_t)milliseconds API_AVAILABLE(macos(12.0), ios(15.0)) __attribute__((swift_attr("@_unavailableFromAsync")));
@property (readwrite) uint64_t signaledValue;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14), ios(12.0))
@interface MTLSharedEventHandle : NSObject <NSSecureCoding> {
@protected
    struct MTLSharedEventHandlePrivate *_priv;
}
@property (readonly, nullable) NSString *label;
@end

#ifdef __cplusplus
}
#endif
