#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol GCPhysicalInputElement;
@protocol GCPhysicalInputSource;
@protocol GCPhysicalInputExtents;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCLinearInput <NSObject>
@property (copy, atomic, nullable) void (^valueDidChangeHandler)(__kindof id<GCPhysicalInputElement> _Nonnull __strong, id<GCLinearInput> _Nonnull __strong, float);
@property (readonly) float value;
@property (readonly, getter=isAnalog) BOOL analog;
@property (readonly) BOOL canWrap;
@property (readonly) NSTimeInterval lastValueTimestamp;
@property (readonly) NSTimeInterval lastValueLatency;
@property (readonly, nullable) id<GCPhysicalInputExtents> physicalExtents API_AVAILABLE(ios(26.2), macos(26.2), tvos(26.2), visionos(26.2));
@property (readonly, copy) NSSet<id<GCPhysicalInputSource>> * _Nonnull sources API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
