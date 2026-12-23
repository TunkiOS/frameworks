#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol GCPhysicalInputElement;
@protocol GCPhysicalInputSource;

#ifdef __cplusplus
extern "C" {
#endif

/// How far something was moved.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCRelativeInput <NSObject>
/// Called when it is moved.
@property (copy, atomic, nullable) void (^deltaDidChangeHandler)(__kindof id<GCPhysicalInputElement> _Nonnull __strong, id<GCRelativeInput> _Nonnull __strong, float);
/// How far, since the last time.
@property (readonly) float delta;
/// Whether it can be moved by any amount.
@property (readonly, getter=isAnalog) BOOL analog;
/// When it was last moved, in seconds since the device was started.
@property (readonly) NSTimeInterval lastDeltaTimestamp;
/// How many seconds that took to get here.
@property (readonly) NSTimeInterval lastDeltaLatency;
/// What on the device the value comes from.
@property (readonly, copy) NSSet<id<GCPhysicalInputSource>> * _Nonnull sources API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
