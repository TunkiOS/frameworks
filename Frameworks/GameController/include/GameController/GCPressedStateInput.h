#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol GCPhysicalInputElement;
@protocol GCPhysicalInputSource;

#ifdef __cplusplus
extern "C" {
#endif

/// Whether something is pressed.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCPressedStateInput <NSObject>
/// Called when it is pressed or let go.
@property (copy, atomic, nullable) void (^pressedDidChangeHandler)(__kindof id<GCPhysicalInputElement> _Nonnull __strong, id<GCPressedStateInput> _Nonnull __strong, BOOL);
/// Whether it is.
@property (readonly, getter=isPressed) BOOL pressed;
/// When that last changed, in seconds since the device was started.
@property (readonly) NSTimeInterval lastPressedStateTimestamp;
/// How many seconds the last change took to get here.
@property (readonly) NSTimeInterval lastPressedStateLatency;
/// What on the device the value comes from.
@property (readonly, copy) NSSet<id<GCPhysicalInputSource>> * _Nonnull sources API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
