#pragma once
#include <os/availability.h>
#import <GameController/GCExtendedGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The parts of an Xbox controller.
API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCXboxGamepad : GCExtendedGamepad
/// The first paddle, if there is one.
@property (readonly, nonatomic, nullable) GCControllerButtonInput *paddleButton1;
/// The second paddle, if there is one.
@property (readonly, nonatomic, nullable) GCControllerButtonInput *paddleButton2;
/// The third paddle, if there is one.
@property (readonly, nonatomic, nullable) GCControllerButtonInput *paddleButton3;
/// The fourth paddle, if there is one.
@property (readonly, nonatomic, nullable) GCControllerButtonInput *paddleButton4;
/// The button that shares, if there is one.
@property (readonly, nonatomic, nullable) GCControllerButtonInput *buttonShare API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@end

#ifdef __cplusplus
}
#endif
