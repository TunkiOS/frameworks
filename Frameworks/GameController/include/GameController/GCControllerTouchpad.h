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

enum __attribute__((swift_name("GCControllerTouchpad.TouchState"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) GCTouchState : NSInteger {
    GCTouchStateUp,
    GCTouchStateDown,
    GCTouchStateMoving
};
@class GCControllerTouchpad;
typedef void (^GCControllerTouchpadHandler)(GCControllerTouchpad * _Nonnull __strong, float, float, float, BOOL) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface GCControllerTouchpad : GCControllerElement
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull button;
@property (copy, nonatomic, nullable) GCControllerTouchpadHandler touchDown;
@property (copy, nonatomic, nullable) GCControllerTouchpadHandler touchMoved;
@property (copy, nonatomic, nullable) GCControllerTouchpadHandler touchUp;
@property (readonly, nonatomic) GCControllerDirectionPad * _Nonnull touchSurface;
@property (readonly, nonatomic) GCTouchState touchState;
@property (nonatomic) BOOL reportsAbsoluteTouchSurfaceValues;
- (void)setValueForXAxis:(float)xAxis yAxis:(float)yAxis touchDown:(BOOL)touchDown buttonValue:(float)buttonValue;
@end

#ifdef __cplusplus
}
#endif
