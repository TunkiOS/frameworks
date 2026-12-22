#pragma once
#include <os/availability.h>
#import <GameController/GCDevicePhysicalInput.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface GCControllerInputState : NSObject <GCDevicePhysicalInputState>
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface GCControllerLiveInput : GCControllerInputState <GCDevicePhysicalInput>
@property (readonly, nullable) GCControllerLiveInput *unmappedInput;
- (nonnull GCControllerInputState *)capture;
- (nullable GCControllerInputState<GCDevicePhysicalInputStateDiff> *)nextInputState;
@end

#ifdef __cplusplus
}
#endif
