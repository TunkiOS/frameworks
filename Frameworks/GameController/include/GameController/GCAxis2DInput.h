#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCTypes.h>

@protocol GCPhysicalInputElement;
@protocol GCPhysicalInputSource;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.4), macos(14.3), tvos(17.4), visionos(1.1))
@protocol GCAxis2DInput <NSObject>
@property (copy, atomic, nullable) void (^valueDidChangeHandler)(__kindof id<GCPhysicalInputElement> _Nonnull __strong, id<GCAxis2DInput> _Nonnull __strong, GCPoint2);
@property (readonly) GCPoint2 value;
@property (readonly, getter=isAnalog) BOOL analog;
@property (readonly) BOOL canWrap;
@property (readonly) NSTimeInterval lastValueTimestamp;
@property (readonly) NSTimeInterval lastValueLatency;
@property (readonly, copy) NSSet<id<GCPhysicalInputSource>> * _Nonnull sources;
@end

#ifdef __cplusplus
}
#endif
