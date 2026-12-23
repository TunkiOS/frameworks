#pragma once
#include <os/availability.h>
#import <GameController/GCControllerElement.h>

@class GCControllerButtonInput;
/// Gets a button, its new value and whether it is pressed.
typedef void (^GCControllerButtonValueChangedHandler)(GCControllerButtonInput * _Nonnull __strong, float, BOOL) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
/// Gets a button, its value, and whether it is pressed and touched.
typedef void (^GCControllerButtonTouchedChangedHandler)(GCControllerButtonInput * _Nonnull __strong, float, BOOL, BOOL) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

#ifdef __cplusplus
extern "C" {
#endif

/// A button.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCControllerButtonInput : GCControllerElement
/// Called when the value changes.
@property (copy, nonatomic, nullable) GCControllerButtonValueChangedHandler valueChangedHandler;
/// Called when the button is pressed or let go.
@property (copy, nonatomic, nullable) GCControllerButtonValueChangedHandler pressedChangedHandler API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0));
/// Called when the button is touched or no longer is.
@property (copy, nonatomic, nullable) GCControllerButtonTouchedChangedHandler touchedChangedHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// How far it is pressed, from 0 to 1.
@property (readonly, nonatomic) float value;
/// Whether it is pressed.
@property (readonly, getter=isPressed, nonatomic) BOOL pressed;
/// Whether it is touched.
@property (readonly, getter=isTouched, nonatomic) BOOL touched;
/// Sets the value, in a state that no longer changes.
- (void)setValue:(float)value API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
