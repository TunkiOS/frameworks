#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol GCPhysicalInputElement;
@protocol GCPhysicalInputSource;
@protocol GCPhysicalInputExtents;

#ifdef __cplusplus
extern "C" {
#endif

/// A value from 0 to 1.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCLinearInput <NSObject>
/// Called when the value changes.
@property (copy, atomic, nullable) void (^valueDidChangeHandler)(__kindof id<GCPhysicalInputElement> _Nonnull __strong, id<GCLinearInput> _Nonnull __strong, float);
/// The value.
@property (readonly) float value;
/// Whether there are values between the ends.
@property (readonly, getter=isAnalog) BOOL analog;
/// Whether the value goes on at the other end after the highest one.
@property (readonly) BOOL canWrap;
/// When the value last changed, in seconds since the device was started.
@property (readonly) NSTimeInterval lastValueTimestamp;
/// How many seconds the last change took to get here.
@property (readonly) NSTimeInterval lastValueLatency;
/// What the value is in real units, if that is known.
@property (readonly, nullable) id<GCPhysicalInputExtents> physicalExtents API_AVAILABLE(ios(26.2), macos(26.2), tvos(26.2), visionos(26.2));
/// What on the device the value comes from.
@property (readonly, copy) NSSet<id<GCPhysicalInputSource>> * _Nonnull sources API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
