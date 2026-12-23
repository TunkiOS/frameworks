#pragma once
#include <os/availability.h>
#import <GameController/GCDevicePhysicalInput.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The parts of a controller at one moment.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface GCControllerInputState : NSObject <GCDevicePhysicalInputState>
@end

/// The parts of a controller as they are.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface GCControllerLiveInput : GCControllerInputState <GCDevicePhysicalInput>
/// The parts, whatever the user has set the buttons to.
@property (readonly, nullable) GCControllerLiveInput *unmappedInput;
/// The parts as they are now.
- (nonnull GCControllerInputState *)capture;
/// The next state that was kept, or nil if there is none.
- (nullable GCControllerInputState<GCDevicePhysicalInputStateDiff> *)nextInputState;
@end

#ifdef __cplusplus
}
#endif
