#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputProfile.h>

@class GCController;
@class GCGamepadSnapshot;
@class GCGamepad;
typedef void (^GCGamepadValueChangedHandler)(GCGamepad * _Nonnull __strong, GCControllerElement * _Nonnull) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.9, 10.12), ios(7.0, 10.0), tvos(9.0, 10.0))
@interface GCGamepad : GCPhysicalInputProfile
@property (readonly, nonatomic, weak) GCController * _Nullable controller;
@property (copy, nonatomic, nullable) GCGamepadValueChangedHandler valueChangedHandler;
- (nonnull GCGamepadSnapshot *)saveSnapshot;
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull dpad;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonA;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonB;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonX;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonY;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull leftShoulder;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull rightShoulder;
@end

#ifdef __cplusplus
}
#endif
