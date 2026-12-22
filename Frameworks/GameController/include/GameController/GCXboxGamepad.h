#pragma once
#include <os/availability.h>
#import <GameController/GCExtendedGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCXboxGamepad : GCExtendedGamepad
@property (readonly, nonatomic, nullable) GCControllerButtonInput *paddleButton1;
@property (readonly, nonatomic, nullable) GCControllerButtonInput *paddleButton2;
@property (readonly, nonatomic, nullable) GCControllerButtonInput *paddleButton3;
@property (readonly, nonatomic, nullable) GCControllerButtonInput *paddleButton4;
@property (readonly, nonatomic, nullable) GCControllerButtonInput *buttonShare API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@end

#ifdef __cplusplus
}
#endif
