#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputProfile.h>

@class GCController;
@class GCMicroGamepadSnapshot;

#ifdef __cplusplus
extern "C" {
#endif

/// The direction pad of a small gamepad.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputMicroGamepadDpad API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The button A of a small gamepad.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputMicroGamepadButtonA API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The button X of a small gamepad.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputMicroGamepadButtonX API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The menu button of a small gamepad.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputMicroGamepadButtonMenu API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@class GCMicroGamepad;
/// Gets a gamepad and the part of it that has changed.
typedef void (^GCMicroGamepadValueChangedHandler)(GCMicroGamepad * _Nonnull __strong, GCControllerElement * _Nonnull) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));

/// The parts of a small gamepad, such as a remote.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0))
@interface GCMicroGamepad : GCPhysicalInputProfile
/// The controller that this belongs to.
@property (readonly, nonatomic, weak) GCController * _Nullable controller;
/// Called when any part changes.
@property (copy, nonatomic, nullable) GCMicroGamepadValueChangedHandler valueChangedHandler;
/// The state as it is now, which no longer changes.
- (nonnull GCMicroGamepadSnapshot *)saveSnapshot API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0));
/// The direction pad, which may be a touch surface.
@property (readonly, nonatomic, strong) GCControllerDirectionPad * _Nonnull dpad;
/// The button A.
@property (readonly, nonatomic, strong) GCControllerButtonInput * _Nonnull buttonA;
/// The button X.
@property (readonly, nonatomic, strong) GCControllerButtonInput * _Nonnull buttonX;
/// The menu button.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonMenu API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
/// Whether places are from the middle of the surface, not from where the finger touched.
@property (nonatomic) BOOL reportsAbsoluteDpadValues;
/// Whether directions turn with the remote when it is held across.
@property (nonatomic) BOOL allowsRotation;
/// Takes the values of another, in a state that no longer changes.
- (void)setStateFromMicroGamepad:(nonnull GCMicroGamepad *)microGamepad API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
