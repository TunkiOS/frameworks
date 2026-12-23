#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol GCPhysicalInputElement;
@protocol GCPhysicalInputSource;

#ifdef __cplusplus
extern "C" {
#endif

/// Which of several places something is in.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCSwitchPositionInput <NSObject>
/// Called when it is in another place.
@property (copy, atomic, nullable) void (^positionDidChangeHandler)(__kindof id<GCPhysicalInputElement> _Nonnull __strong, id<GCSwitchPositionInput> _Nonnull __strong, NSInteger);
/// The place.
@property (readonly) NSInteger position;
/// The places that there are.
@property (readonly) NSRange positionRange;
/// Whether it can only go from one place to the next.
@property (readonly, getter=isSequential) BOOL sequential;
/// Whether the value goes on at the other end after the highest one.
@property (readonly) BOOL canWrap;
/// When that last changed, in seconds since the device was started.
@property (readonly) NSTimeInterval lastPositionTimestamp;
/// How many seconds the last change took to get here.
@property (readonly) NSTimeInterval lastPositionLatency;
/// What on the device the value comes from.
@property (readonly, copy) NSSet<id<GCPhysicalInputSource>> * _Nonnull sources API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
