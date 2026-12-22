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

/// An accessory was connected.
__attribute__((visibility("default"))) extern NSString *const GCSpatialAccessoryDidConnectNotification API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(macos, ios, tvos);
/// An accessory is gone.
__attribute__((visibility("default"))) extern NSString *const GCSpatialAccessoryDidDisconnectNotification API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(macos, ios, tvos);

/// An accessory whose place in space is known.
API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(macos, ios, tvos)
@interface GCSpatialAccessory : NSObject <GCDevice>
/// Whether it is of a kind.
- (BOOL)conformsToDeviceType:(nonnull GCDeviceType *)type;
/// Its parts, if it has any.
@property (readonly, strong, nullable) id<GCDevicePhysicalInput> input;
/// What shakes it, if anything does.
@property (readonly, strong, nullable) GCDeviceHaptics *haptics;
@end

/// Finding accessories.
@interface GCSpatialAccessory(Discovery)
/// All that are connected.
@property (readonly, class) NSArray<GCSpatialAccessory *> * _Nonnull spatialAccessories;
@end

#ifdef __cplusplus
}
#endif
