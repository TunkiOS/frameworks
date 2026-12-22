#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputProfile.h>

@class GCController;
@class GCMicroGamepadSnapshot;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputMicroGamepadDpad API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputMicroGamepadButtonA API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputMicroGamepadButtonX API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputMicroGamepadButtonMenu API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@class GCMicroGamepad;
typedef void (^GCMicroGamepadValueChangedHandler)(GCMicroGamepad * _Nonnull __strong, GCControllerElement * _Nonnull) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0))
@interface GCMicroGamepad : GCPhysicalInputProfile
@property (readonly, nonatomic, weak) GCController * _Nullable controller;
@property (copy, nonatomic, nullable) GCMicroGamepadValueChangedHandler valueChangedHandler;
- (nonnull GCMicroGamepadSnapshot *)saveSnapshot API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0), tvos(9.0, 13.0));
@property (readonly, nonatomic, strong) GCControllerDirectionPad * _Nonnull dpad;
@property (readonly, nonatomic, strong) GCControllerButtonInput * _Nonnull buttonA;
@property (readonly, nonatomic, strong) GCControllerButtonInput * _Nonnull buttonX;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull buttonMenu API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
@property (nonatomic) BOOL reportsAbsoluteDpadValues;
@property (nonatomic) BOOL allowsRotation;
- (void)setStateFromMicroGamepad:(nonnull GCMicroGamepad *)microGamepad API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
