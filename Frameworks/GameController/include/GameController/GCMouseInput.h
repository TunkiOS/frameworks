#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCPhysicalInputProfile.h>

@class GCDeviceCursor;
@class GCMouseInput;
/// Gets a mouse and how far it was moved.
typedef void (^GCMouseMoved)(GCMouseInput * _Nonnull __strong, float, float) API_AVAILABLE(macos(11.0), ios(14.0));

#ifdef __cplusplus
extern "C" {
#endif

/// The movement and buttons of a mouse.
API_AVAILABLE(macos(11.0), ios(14.0))
@interface GCMouseInput : GCPhysicalInputProfile
/// Called when it is moved.
@property (copy, nonatomic, nullable) GCMouseMoved mouseMovedHandler;
/// The wheel.
@property (readonly, nonatomic) GCDeviceCursor * _Nonnull scroll;
/// The left button.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull leftButton;
/// The right button, if there is one.
@property (readonly, nonatomic, nullable) GCControllerButtonInput *rightButton;
/// The middle button, if there is one.
@property (readonly, nonatomic, nullable) GCControllerButtonInput *middleButton;
/// Other buttons.
@property (readonly, nonatomic, nullable) NSArray<GCControllerButtonInput *> *auxiliaryButtons;
@end

#ifdef __cplusplus
}
#endif
