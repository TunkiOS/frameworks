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

API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos)
@interface GCRacingWheelInputState : NSObject <GCDevicePhysicalInputState>
@property (readonly) GCSteeringWheelElement * _Nonnull wheel;
@property (readonly, nullable) id<GCButtonElement> acceleratorPedal;
@property (readonly, nullable) id<GCButtonElement> brakePedal;
@property (readonly, nullable) id<GCButtonElement> clutchPedal;
@property (readonly, nullable) GCGearShifterElement *shifter;
@end

API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos)
@interface GCRacingWheelInput : GCRacingWheelInputState <GCDevicePhysicalInput>
- (nonnull GCRacingWheelInputState *)capture;
- (nullable GCRacingWheelInputState<GCDevicePhysicalInputStateDiff> *)nextInputState;
@end

#ifdef __cplusplus
}
#endif
