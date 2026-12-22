#pragma once
#include <os/availability.h>
#import <GameController/GCControllerElement.h>

@class GCControllerAxisInput;
typedef void (^GCControllerAxisValueChangedHandler)(GCControllerAxisInput * _Nonnull __strong, float) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCControllerAxisInput : GCControllerElement
@property (copy, nonatomic, nullable) GCControllerAxisValueChangedHandler valueChangedHandler;
@property (readonly, nonatomic) float value;
- (void)setValue:(float)value API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
