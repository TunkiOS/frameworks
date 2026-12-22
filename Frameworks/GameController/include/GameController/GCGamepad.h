#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputProfile.h>

@class GCController;
@class GCGamepadSnapshot;
@class GCGamepad;
/// Gets a gamepad and the part of it that has changed.
typedef void (^GCGamepadValueChangedHandler)(GCGamepad * _Nonnull __strong, GCControllerElement * _Nonnull) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));

#ifdef __cplusplus
extern "C" {
#endif

/// The parts of an older kind of gamepad with no sticks.
API_DEPRECATED("No longer supported.", macos(10.9, 10.12), ios(7.0, 10.0), tvos(9.0, 10.0))
@interface GCGamepad : GCPhysicalInputProfile
/// The controller that this belongs to.
@property (readonly, nonatomic, weak) GCController * _Nullable controller;
/// Called when any part changes.
@property (copy, nonatomic, nullable) GCGamepadValueChangedHandler valueChangedHandler;
/// The state as it is now, which no longer changes.
- (nonnull GCGamepadSnapshot *)saveSnapshot;
/// The direction pad.
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull dpad;
/// The button A.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonA;
/// The button B.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonB;
/// The button X.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonX;
/// The button Y.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonY;
/// The button on the left shoulder.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull leftShoulder;
/// The button on the right shoulder.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull rightShoulder;
@end

#ifdef __cplusplus
}
#endif
