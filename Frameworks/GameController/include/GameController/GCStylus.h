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

/// A pen was connected.
__attribute__((visibility("default"))) extern NSString *const GCStylusDidConnectNotification API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);
/// A pen is gone.
__attribute__((visibility("default"))) extern NSString *const GCStylusDidDisconnectNotification API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);

/// A pen.
API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos)
@interface GCStylus : NSObject <GCDevice>
/// Its parts, if it has any.
@property (readonly, strong, nullable) id<GCDevicePhysicalInput> input;
/// What shakes it, if anything does.
@property (readonly, strong, nullable) GCDeviceHaptics *haptics;
@end

/// Finding pens.
@interface GCStylus(Discovery)
/// All that are connected.
@property (readonly, class) NSArray<GCStylus *> * _Nonnull styli;
@end

#ifdef __cplusplus
}
#endif
