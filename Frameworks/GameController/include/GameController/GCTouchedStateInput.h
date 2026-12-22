#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol GCPhysicalInputElement;
@protocol GCPhysicalInputSource;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCTouchedStateInput <NSObject>
@property (copy, atomic, nullable) void (^touchedDidChangeHandler)(__kindof id<GCPhysicalInputElement> _Nonnull __strong, id<GCTouchedStateInput> _Nonnull __strong, BOOL);
@property (readonly, getter=isTouched) BOOL touched;
@property (readonly) NSTimeInterval lastTouchedStateTimestamp;
@property (readonly) NSTimeInterval lastTouchedStateLatency;
@property (readonly, copy) NSSet<id<GCPhysicalInputSource>> * _Nonnull sources API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
