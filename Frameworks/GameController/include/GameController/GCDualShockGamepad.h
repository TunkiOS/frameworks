#pragma once
#include <os/availability.h>
#import <GameController/GCExtendedGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The parts of a PlayStation 4 controller.
API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCDualShockGamepad : GCExtendedGamepad
/// Pressing the touchpad.
@property (readonly, nonatomic) GCControllerButtonInput *touchpadButton;
/// Where the first finger is on the touchpad.
@property (readonly, nonatomic) GCControllerDirectionPad *touchpadPrimary;
/// Where the second finger is on the touchpad.
@property (readonly, nonatomic) GCControllerDirectionPad *touchpadSecondary;
@end

#ifdef __cplusplus
}
#endif
