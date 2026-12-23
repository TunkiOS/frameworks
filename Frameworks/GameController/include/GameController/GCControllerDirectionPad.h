#pragma once
#include <os/availability.h>
#import <GameController/GCControllerElement.h>

@class GCControllerAxisInput;
@class GCControllerButtonInput;
@class GCControllerDirectionPad;
/// Gets a direction pad and its new values.
typedef void (^GCControllerDirectionPadValueChangedHandler)(GCControllerDirectionPad * _Nonnull __strong, float, float) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));

#ifdef __cplusplus
extern "C" {
#endif

/// A direction pad or stick.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCControllerDirectionPad : GCControllerElement
/// Called when one of the values changes.
@property (copy, nonatomic, nullable) GCControllerDirectionPadValueChangedHandler valueChangedHandler;
/// How far it is moved across.
@property (readonly, nonatomic) GCControllerAxisInput * _Nonnull xAxis;
/// How far it is moved up.
@property (readonly, nonatomic) GCControllerAxisInput * _Nonnull yAxis;
/// How far it is moved up, as a button.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull up;
/// How far it is moved down, as a button.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull down;
/// How far it is moved left, as a button.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull left;
/// How far it is moved right, as a button.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull right;
/// Sets the values, in a state that no longer changes.
- (void)setValueForXAxis:(float)xAxis yAxis:(float)yAxis API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
