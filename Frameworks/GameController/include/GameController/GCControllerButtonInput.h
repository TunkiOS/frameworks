#pragma once
#include <os/availability.h>
#import <GameController/GCControllerElement.h>

@class GCControllerButtonInput;
typedef void (^GCControllerButtonValueChangedHandler)(GCControllerButtonInput * _Nonnull __strong, float, BOOL) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
typedef void (^GCControllerButtonTouchedChangedHandler)(GCControllerButtonInput * _Nonnull __strong, float, BOOL, BOOL) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCControllerButtonInput : GCControllerElement
@property (copy, nonatomic, nullable) GCControllerButtonValueChangedHandler valueChangedHandler;
@property (copy, nonatomic, nullable) GCControllerButtonValueChangedHandler pressedChangedHandler API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0));
@property (copy, nonatomic, nullable) GCControllerButtonTouchedChangedHandler touchedChangedHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) float value;
@property (readonly, getter=isPressed, nonatomic) BOOL pressed;
@property (readonly, getter=isTouched, nonatomic) BOOL touched;
- (void)setValue:(float)value API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
