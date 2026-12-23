#pragma once
#include <os/availability.h>
#import <GameController/GCExtendedGamepad.h>
#import <GameController/GCDualSenseAdaptiveTrigger.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The parts of a PlayStation 5 controller.
API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5))
@interface GCDualSenseGamepad : GCExtendedGamepad
/// Pressing the touchpad.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull touchpadButton;
/// Where the first finger is on the touchpad.
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull touchpadPrimary;
/// Where the second finger is on the touchpad.
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull touchpadSecondary;
/// The trigger on the left.
@property (readonly, nonatomic) GCDualSenseAdaptiveTrigger * _Nonnull leftTrigger;
/// The trigger on the right.
@property (readonly, nonatomic) GCDualSenseAdaptiveTrigger * _Nonnull rightTrigger;
@end

#ifdef __cplusplus
}
#endif
