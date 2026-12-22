#pragma once
#include <os/availability.h>
#import <GameController/GCDevicePhysicalInput.h>

@protocol GCButtonInput;
@protocol GCSwitchInput;
@class GCSteeringWheelElement;
@class GCGearShifterElement;

#ifdef __cplusplus
extern "C" {
#endif

/// The parts of a steering wheel at one moment.
API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos)
@interface GCRacingWheelInputState : NSObject <GCDevicePhysicalInputState>
/// The wheel itself.
@property (readonly) GCSteeringWheelElement * _Nonnull wheel;
/// The pedal to go faster, if there is one.
@property (readonly, nullable) id<GCButtonElement> acceleratorPedal;
/// The brake, if there is one.
@property (readonly, nullable) id<GCButtonElement> brakePedal;
/// The clutch, if there is one.
@property (readonly, nullable) id<GCButtonElement> clutchPedal;
/// The gear lever, if there is one.
@property (readonly, nullable) GCGearShifterElement *shifter;
@end

/// The parts of a steering wheel as they are.
API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos)
@interface GCRacingWheelInput : GCRacingWheelInputState <GCDevicePhysicalInput>
/// The parts as they are now.
- (nonnull GCRacingWheelInputState *)capture;
/// The next state that was kept, or nil if there is none.
- (nullable GCRacingWheelInputState<GCDevicePhysicalInputStateDiff> *)nextInputState;
@end

#ifdef __cplusplus
}
#endif
