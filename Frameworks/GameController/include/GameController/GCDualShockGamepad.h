#pragma once
#include <os/availability.h>
#import <GameController/GCExtendedGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCDualShockGamepad : GCExtendedGamepad
@property (readonly, nonatomic) GCControllerButtonInput *touchpadButton;
@property (readonly, nonatomic) GCControllerDirectionPad *touchpadPrimary;
@property (readonly, nonatomic) GCControllerDirectionPad *touchpadSecondary;
@end

#ifdef __cplusplus
}
#endif
