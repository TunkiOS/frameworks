#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCTypes.h>

@protocol GCPhysicalInputElement;
@protocol GCPhysicalInputSource;

#ifdef __cplusplus
extern "C" {
#endif

/// Two values that belong together, such as those of a stick.
API_AVAILABLE(ios(17.4), macos(14.3), tvos(17.4), visionos(1.1))
@protocol GCAxis2DInput <NSObject>
/// Called when a value changes.
@property (copy, atomic, nullable) void (^valueDidChangeHandler)(__kindof id<GCPhysicalInputElement> _Nonnull __strong, id<GCAxis2DInput> _Nonnull __strong, GCPoint2);
/// The values, from -1 to 1.
@property (readonly) GCPoint2 value;
/// Whether there are values between the ends.
@property (readonly, getter=isAnalog) BOOL analog;
/// Whether the value goes on at the other end after the highest one.
@property (readonly) BOOL canWrap;
/// When the value last changed, in seconds since the device was started.
@property (readonly) NSTimeInterval lastValueTimestamp;
/// How many seconds the last change took to get here.
@property (readonly) NSTimeInterval lastValueLatency;
/// What on the device the value comes from.
@property (readonly, copy) NSSet<id<GCPhysicalInputSource>> * _Nonnull sources;
@end

#ifdef __cplusplus
}
#endif
