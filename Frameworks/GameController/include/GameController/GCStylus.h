#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCDevice.h>

@class GCDeviceHaptics;
@protocol GCDevicePhysicalInput;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const GCStylusDidConnectNotification API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);
__attribute__((visibility("default"))) extern NSString *const GCStylusDidDisconnectNotification API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);

API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos)
@interface GCStylus : NSObject <GCDevice>
@property (readonly, strong, nullable) id<GCDevicePhysicalInput> input;
@property (readonly, strong, nullable) GCDeviceHaptics *haptics;
@end

@interface GCStylus(Discovery)
@property (readonly, class) NSArray<GCStylus *> * _Nonnull styli;
@end

#ifdef __cplusplus
}
#endif
