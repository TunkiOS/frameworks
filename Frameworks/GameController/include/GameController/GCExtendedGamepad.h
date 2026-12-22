#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputProfile.h>

@class GCController;
@class GCExtendedGamepadSnapshot;
@class GCExtendedGamepad;
typedef void (^GCExtendedGamepadValueChangedHandler)(GCExtendedGamepad * _Nonnull __strong, GCControllerElement * _Nonnull) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCExtendedGamepad : GCPhysicalInputProfile
@property (readonly, nonatomic, weak) GCController * _Nullable controller;
@property (copy, nonatomic, nullable) GCExtendedGamepadValueChangedHandler valueChangedHandler;
- (nonnull GCExtendedGamepadSnapshot *)saveSnapshot API_DEPRECATED("No longer supported.", macos(10.9, 10.15), ios(7.0, 13.0), tvos(9.0, 13.0));
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull dpad;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonA;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonB;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonX;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonY;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonMenu API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
@property (readonly, nonatomic, nullable) GCControllerButtonInput *buttonOptions API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
@property (readonly, nonatomic, nullable) GCControllerButtonInput *buttonHome API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull leftThumbstick;
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull rightThumbstick;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull leftShoulder;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull rightShoulder;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull leftTrigger;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull rightTrigger;
@property (readonly, nonatomic, nullable) GCControllerButtonInput *leftThumbstickButton API_AVAILABLE(ios(12.1), macos(10.14.1), tvos(12.1));
@property (readonly, nonatomic, nullable) GCControllerButtonInput *rightThumbstickButton API_AVAILABLE(ios(12.1), macos(10.14.1), tvos(12.1));
- (void)setStateFromExtendedGamepad:(nonnull GCExtendedGamepad *)extendedGamepad API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
