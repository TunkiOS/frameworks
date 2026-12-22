#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol GCPhysicalInputElement;
@protocol GCPhysicalInputSource;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCSwitchPositionInput <NSObject>
@property (copy, atomic, nullable) void (^positionDidChangeHandler)(__kindof id<GCPhysicalInputElement> _Nonnull __strong, id<GCSwitchPositionInput> _Nonnull __strong, NSInteger);
@property (readonly) NSInteger position;
@property (readonly) NSRange positionRange;
@property (readonly, getter=isSequential) BOOL sequential;
@property (readonly) BOOL canWrap;
@property (readonly) NSTimeInterval lastPositionTimestamp;
@property (readonly) NSTimeInterval lastPositionLatency;
@property (readonly, copy) NSSet<id<GCPhysicalInputSource>> * _Nonnull sources API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
