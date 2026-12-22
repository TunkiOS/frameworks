#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCDevicePhysicalInputState.h>
#import <GameController/GCDevicePhysicalInputStateDiff.h>

@protocol GCDevice;

#ifdef __cplusplus
extern "C" {
#endif

/// The parts of a device as they are.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCDevicePhysicalInput <GCDevicePhysicalInputState>
/// The device.
@property (readonly, weak) id<GCDevice> _Nullable device;
/// The queue that handlers are called on.
@property (atomic, strong, nullable) dispatch_queue_t queue API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
/// Called with a part when it has changed.
@property (copy, atomic, nullable) void (^elementValueDidChangeHandler)(__kindof id<GCDevicePhysicalInput> _Nonnull __strong, __kindof id<GCPhysicalInputElement> _Nonnull);
/// The parts as they are now.
- (nonnull __kindof id<GCDevicePhysicalInputState>)capture;
/// Called when a new state was kept.
@property (copy, atomic, nullable) void (^inputStateAvailableHandler)(__kindof id<GCDevicePhysicalInput> _Nonnull);
/// How many states to keep until they are asked for.
@property (readwrite, atomic) NSInteger inputStateQueueDepth;
/// The next state that was kept, or nil if there is none.
- (nullable __kindof id<GCDevicePhysicalInputState,GCDevicePhysicalInputStateDiff>)nextInputState;
/// The state at the time of an accessory's place in space, or nil.
- (nullable __kindof id<GCDevicePhysicalInputState>)inputStateForSpatialAccessoryAnchorTimestamp:(NSTimeInterval)timestamp API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(macos, ios, tvos);
@end

#ifdef __cplusplus
}
#endif
