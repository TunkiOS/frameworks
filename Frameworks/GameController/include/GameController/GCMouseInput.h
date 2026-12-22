#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCPhysicalInputProfile.h>

@class GCDeviceCursor;
@class GCMouseInput;
typedef void (^GCMouseMoved)(GCMouseInput * _Nonnull __strong, float, float) API_AVAILABLE(macos(11.0), ios(14.0));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0))
@interface GCMouseInput : GCPhysicalInputProfile
@property (copy, nonatomic, nullable) GCMouseMoved mouseMovedHandler;
@property (readonly, nonatomic) GCDeviceCursor * _Nonnull scroll;
@property (readonly, nonatomic) GCControllerButtonInput * _Nonnull leftButton;
@property (readonly, nonatomic, nullable) GCControllerButtonInput *rightButton;
@property (readonly, nonatomic, nullable) GCControllerButtonInput *middleButton;
@property (readonly, nonatomic, nullable) NSArray<GCControllerButtonInput *> *auxiliaryButtons;
@end

#ifdef __cplusplus
}
#endif
