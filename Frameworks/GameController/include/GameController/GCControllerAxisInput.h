#pragma once
#include <os/availability.h>
#import <GameController/GCControllerElement.h>

@class GCControllerAxisInput;
/// Gets an axis and its new value.
typedef void (^GCControllerAxisValueChangedHandler)(GCControllerAxisInput * _Nonnull __strong, float) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));

#ifdef __cplusplus
extern "C" {
#endif

/// One direction of a stick or direction pad.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCControllerAxisInput : GCControllerElement
/// Called when the value changes.
@property (copy, nonatomic, nullable) GCControllerAxisValueChangedHandler valueChangedHandler;
/// The value, from -1 to 1.
@property (readonly, nonatomic) float value;
/// Sets the value, in a state that no longer changes.
- (void)setValue:(float)value API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
