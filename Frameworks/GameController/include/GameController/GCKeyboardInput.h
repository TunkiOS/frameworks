#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCPhysicalInputProfile.h>

@class GCKeyboardInput;
/// Gets a keyboard, a key, and whether it is pressed.
typedef void (^GCKeyboardValueChangedHandler)(GCKeyboardInput * _Nonnull __strong, GCControllerButtonInput * _Nonnull __strong, GCKeyCode, BOOL) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

#ifdef __cplusplus
extern "C" {
#endif

/// The keys of a keyboard.
API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCKeyboardInput : GCPhysicalInputProfile
/// Called when a key is pressed or let go.
@property (copy, nonatomic, nullable) GCKeyboardValueChangedHandler keyChangedHandler;
/// Whether any key is pressed.
@property (readonly, getter=isAnyKeyPressed, nonatomic) BOOL anyKeyPressed;
/// The key with a number, or nil.
- (GCControllerButtonInput * _Nullable)buttonForKeyCode:(GCKeyCode)code;
@end

#ifdef __cplusplus
}
#endif
