#pragma once
#include <os/availability.h>
#import <GameController/GCControllerElement.h>

@class GCControllerDirectionPad;
@class GCControllerButtonInput;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GCTouchState : NSInteger;
typedef enum GCTouchState GCTouchState;

/// What a finger does.
enum __attribute__((swift_name("GCControllerTouchpad.TouchState"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) GCTouchState : NSInteger {
    /// It isn't there.
    GCTouchStateUp,
    /// It has touched.
    GCTouchStateDown,
    /// It moves.
    GCTouchStateMoving
};
@class GCControllerTouchpad;
/// Gets a touchpad, the place of the finger, and whether the pad is pressed.
typedef void (^GCControllerTouchpadHandler)(GCControllerTouchpad * _Nonnull __strong, float, float, float, BOOL) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));

/// The touchpad of a controller.
API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface GCControllerTouchpad : GCControllerElement
/// Pressing it.
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull button;
/// Called when a finger touches.
@property (copy, nonatomic, nullable) GCControllerTouchpadHandler touchDown;
/// Called when a finger moves.
@property (copy, nonatomic, nullable) GCControllerTouchpadHandler touchMoved;
/// Called when a finger is lifted.
@property (copy, nonatomic, nullable) GCControllerTouchpadHandler touchUp;
/// Where the finger is.
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull touchSurface;
/// What the finger does.
@property (readonly, nonatomic) GCTouchState touchState;
/// Whether places are from the middle of the pad, not from where the finger touched.
@property (nonatomic) BOOL reportsAbsoluteTouchSurfaceValues;
/// Sets the values, in a state that no longer changes.
- (void)setValueForXAxis:(float)xAxis yAxis:(float)yAxis touchDown:(BOOL)touchDown buttonValue:(float)buttonValue;
@end

#ifdef __cplusplus
}
#endif
