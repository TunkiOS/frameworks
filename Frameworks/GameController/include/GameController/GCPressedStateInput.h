#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol GCPhysicalInputElement;
@protocol GCPhysicalInputSource;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCPressedStateInput <NSObject>
@property (copy, atomic, nullable) void (^pressedDidChangeHandler)(__kindof id<GCPhysicalInputElement> _Nonnull __strong, id<GCPressedStateInput> _Nonnull __strong, BOOL);
@property (readonly, getter=isPressed) BOOL pressed;
@property (readonly) NSTimeInterval lastPressedStateTimestamp;
@property (readonly) NSTimeInterval lastPressedStateLatency;
@property (readonly, copy) NSSet<id<GCPhysicalInputSource>> * _Nonnull sources API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
