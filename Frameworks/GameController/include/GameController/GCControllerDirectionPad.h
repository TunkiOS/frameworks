#pragma once
#include <os/availability.h>
#import <GameController/GCControllerElement.h>

@class GCControllerAxisInput;
@class GCControllerButtonInput;
@class GCControllerDirectionPad;
typedef void (^GCControllerDirectionPadValueChangedHandler)(GCControllerDirectionPad * _Nonnull __strong, float, float) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCControllerDirectionPad : GCControllerElement
@property (copy, nonatomic, nullable) GCControllerDirectionPadValueChangedHandler valueChangedHandler;
@property (readonly, nonatomic) GCControllerAxisInput * _Nonnull xAxis;
@property (readonly, nonatomic) GCControllerAxisInput * _Nonnull yAxis;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull up;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull down;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull left;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull right;
- (void)setValueForXAxis:(float)xAxis yAxis:(float)yAxis API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
