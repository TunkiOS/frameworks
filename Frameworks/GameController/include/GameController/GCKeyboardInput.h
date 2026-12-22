#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCPhysicalInputProfile.h>

@class GCKeyboardInput;
typedef void (^GCKeyboardValueChangedHandler)(GCKeyboardInput * _Nonnull __strong, GCControllerButtonInput * _Nonnull __strong, GCKeyCode, BOOL) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCKeyboardInput : GCPhysicalInputProfile
@property (copy, nonatomic, nullable) GCKeyboardValueChangedHandler keyChangedHandler;
@property (readonly, getter=isAnyKeyPressed, nonatomic) BOOL anyKeyPressed;
- (GCControllerButtonInput * _Nullable)buttonForKeyCode:(GCKeyCode)code;
@end

#ifdef __cplusplus
}
#endif
