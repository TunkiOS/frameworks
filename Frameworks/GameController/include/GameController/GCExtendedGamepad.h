#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputProfile.h>

@class GCController;
@class GCExtendedGamepadSnapshot;
@class GCExtendedGamepad;
/// Gets a gamepad and the part of it that has changed.
typedef void (^GCExtendedGamepadValueChangedHandler)(GCExtendedGamepad * _Nonnull __strong, GCControllerElement * _Nonnull) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));

#ifdef __cplusplus
extern "C" {
#endif

/// The parts of a gamepad with two sticks.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCExtendedGamepad : GCPhysicalInputProfile
/// The controller that this belongs to.
@property (readonly, nonatomic, weak) GCController * _Nullable controller;
/// Called when any part changes.
@property (copy, nonatomic, nullable) GCExtendedGamepadValueChangedHandler valueChangedHandler;
/// The state as it is now, which no longer changes.
- (nonnull GCExtendedGamepadSnapshot *)saveSnapshot API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));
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
/// The menu button.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonMenu API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
/// The second button for menus, if there is one.
@property (readonly, nonatomic, nullable) GCControllerButtonInput *buttonOptions API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
/// The button with the maker's sign, if there is one.
@property (readonly, nonatomic, nullable) GCControllerButtonInput *buttonHome API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// The left stick.
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull leftThumbstick;
/// The right stick.
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull rightThumbstick;
/// The button on the left shoulder.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull leftShoulder;
/// The button on the right shoulder.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull rightShoulder;
/// The trigger on the left.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull leftTrigger;
/// The trigger on the right.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull rightTrigger;
/// Pressing the left stick, if that is possible.
@property (readonly, nonatomic, nullable) GCControllerButtonInput *leftThumbstickButton API_AVAILABLE(ios(12.1), macos(10.14.1), tvos(12.1));
/// Pressing the right stick, if that is possible.
@property (readonly, nonatomic, nullable) GCControllerButtonInput *rightThumbstickButton API_AVAILABLE(ios(12.1), macos(10.14.1), tvos(12.1));
/// Takes the values of another, in a state that no longer changes.
- (void)setStateFromExtendedGamepad:(nonnull GCExtendedGamepad *)extendedGamepad API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
