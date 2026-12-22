#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCDevice.h>

@class GCDeviceType;
@class GCDeviceHaptics;
@protocol GCDevicePhysicalInput;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const GCSpatialAccessoryDidConnectNotification API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(macos, ios, tvos);
__attribute__((visibility("default"))) extern NSString *const GCSpatialAccessoryDidDisconnectNotification API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(macos, ios, tvos);

API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(macos, ios, tvos)
@interface GCSpatialAccessory : NSObject <GCDevice>
- (BOOL)conformsToDeviceType:(nonnull GCDeviceType *)type;
@property (readonly, strong, nullable) id<GCDevicePhysicalInput> input;
@property (readonly, strong, nullable) GCDeviceHaptics *haptics;
@end

@interface GCSpatialAccessory(Discovery)
@property (readonly, class) NSArray<GCSpatialAccessory *> * _Nonnull spatialAccessories;
@end

#ifdef __cplusplus
}
#endif
