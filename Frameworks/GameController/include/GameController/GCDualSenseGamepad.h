#pragma once
#include <os/availability.h>
#import <GameController/GCExtendedGamepad.h>
#import <GameController/GCDualSenseAdaptiveTrigger.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5))
@interface GCDualSenseGamepad : GCExtendedGamepad
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull touchpadButton;
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull touchpadPrimary;
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull touchpadSecondary;
@property (readonly, nonatomic) GCDualSenseAdaptiveTrigger * _Nonnull leftTrigger;
@property (readonly, nonatomic) GCDualSenseAdaptiveTrigger * _Nonnull rightTrigger;
@end

#ifdef __cplusplus
}
#endif
