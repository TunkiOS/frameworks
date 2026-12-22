#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCDevicePhysicalInputState.h>
#import <GameController/GCDevicePhysicalInputStateDiff.h>

@protocol GCDevice;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCDevicePhysicalInput <GCDevicePhysicalInputState>
@property (readonly, weak) id<GCDevice> _Nullable device;
@property (atomic, strong, nullable) dispatch_queue_t queue API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@property (copy, atomic, nullable) void (^elementValueDidChangeHandler)(__kindof id<GCDevicePhysicalInput> _Nonnull __strong, __kindof id<GCPhysicalInputElement> _Nonnull);
- (nonnull __kindof id<GCDevicePhysicalInputState>)capture;
@property (copy, atomic, nullable) void (^inputStateAvailableHandler)(__kindof id<GCDevicePhysicalInput> _Nonnull);
@property (readwrite, atomic) NSInteger inputStateQueueDepth;
- (nullable __kindof id<GCDevicePhysicalInputState,GCDevicePhysicalInputStateDiff>)nextInputState;
- (nullable __kindof id<GCDevicePhysicalInputState>)inputStateForSpatialAccessoryAnchorTimestamp:(NSTimeInterval)timestamp API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(macos, ios, tvos);
@end

#ifdef __cplusplus
}
#endif
