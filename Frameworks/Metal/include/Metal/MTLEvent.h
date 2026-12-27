#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Keeps work in order within a device.
API_AVAILABLE(ios(12.0), macos(10.14))
NS_SWIFT_SENDABLE
@protocol MTLEvent <NSObject>
/// The device it belongs to.
@property (readonly, nullable) id<MTLDevice> device;
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
@end

/// Has a queue on which events are told.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14), ios(12.0))
@interface MTLSharedEventListener : NSObject
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes one with a queue.
- (nonnull instancetype)initWithDispatchQueue:(nonnull dispatch_queue_t)dispatchQueue __attribute__((objc_designated_initializer));
/// The dispatch queue.
@property (readonly, nonnull) dispatch_queue_t dispatchQueue;
/// The one there is.
+ (nonnull MTLSharedEventListener *)sharedListener API_AVAILABLE(macos(26.0), ios(26.0));
@end

@class MTLSharedEventHandle;
@protocol MTLSharedEvent;
/// A block to call: shared event notification.
typedef void (NS_SWIFT_SENDABLE ^MTLSharedEventNotificationBlock)(id<MTLSharedEvent> _Nonnull __strong, uint64_t);

/// Keeps work in order between devices and the program.
API_AVAILABLE(ios(12.0), macos(10.14))
@protocol MTLSharedEvent <MTLEvent>
/// Has a block called when the value is reached.
- (void)notifyListener:(nonnull MTLSharedEventListener *)listener atValue:(uint64_t)value block:(nonnull MTLSharedEventNotificationBlock)block;
/// Makes a shared event handle.
- (nonnull MTLSharedEventHandle *)newSharedEventHandle;
/// Waits until the value is reached, or some milliseconds have passed.
- (BOOL)waitUntilSignaledValue:(uint64_t)value timeoutMS:(uint64_t)milliseconds API_AVAILABLE(macos(12.0), ios(15.0)) __attribute__((swift_attr("@_unavailableFromAsync")));
/// The signaled value.
@property (readwrite) uint64_t signaledValue;
@end

/// Such an event for another program.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14), ios(12.0))
@interface MTLSharedEventHandle : NSObject <NSSecureCoding> {
@protected
    struct MTLSharedEventHandlePrivate *_priv;
}
/// A name for looking at later.
@property (readonly, nullable) NSString *label;
@end

#ifdef __cplusplus
}
#endif
