#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol GCPhysicalInputElement;
@protocol GCPhysicalInputSource;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCRelativeInput <NSObject>
@property (copy, atomic, nullable) void (^deltaDidChangeHandler)(__kindof id<GCPhysicalInputElement> _Nonnull __strong, id<GCRelativeInput> _Nonnull __strong, float);
@property (readonly) float delta;
@property (readonly, getter=isAnalog) BOOL analog;
@property (readonly) NSTimeInterval lastDeltaTimestamp;
@property (readonly) NSTimeInterval lastDeltaLatency;
@property (readonly, copy) NSSet<id<GCPhysicalInputSource>> * _Nonnull sources API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
