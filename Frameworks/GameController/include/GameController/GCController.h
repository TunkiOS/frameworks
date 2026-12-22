#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCDevice.h>
#import <GameController/GCControllerInput.h>
#import <GameController/GCPhysicalInputProfile.h>
#import <GameController/GCControllerElement.h>
#import <GameController/GCColor.h>
#import <TargetConditionals.h>
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
#import <IOKit/hid/IOHIDBase.h>
#endif

@class GCMotion;
@class CHHapticEngine;
@class GCDeviceLight;
@class GCDeviceBattery;
@class GCGamepad;
@class GCMicroGamepad;
@class GCExtendedGamepad;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull GCControllerDidConnectNotification API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCControllerDidDisconnectNotification API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCControllerDidBecomeCurrentNotification API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCControllerDidStopBeingCurrentNotification API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCControllerUserCustomizationsDidChangeNotification API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
enum __attribute__((enum_extensibility(open))) GCControllerPlayerIndex : NSInteger;
typedef enum GCControllerPlayerIndex GCControllerPlayerIndex;

enum API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0)) GCControllerPlayerIndex : NSInteger {
    GCControllerPlayerIndexUnset API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0)) = -1,
    GCControllerPlayerIndex1 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) = 0,
    GCControllerPlayerIndex2 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)),
    GCControllerPlayerIndex3 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)),
    GCControllerPlayerIndex4 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0))
};

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCController : NSObject <GCDevice>
+ (nonnull NSArray<GCController *> *)controllers API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
@property (readonly, atomic, strong, class, nullable) GCController *current API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (copy, nonatomic, nullable) void (^controllerPausedHandler)(GCController * _Nonnull) API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.9, 10.15), tvos(9.0, 13.0));
@property (readwrite, nonatomic, class) BOOL shouldMonitorBackgroundEvents API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5));
@property (readonly, getter=isAttachedToDevice, nonatomic) BOOL attachedToDevice API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0));
@property (nonatomic) GCControllerPlayerIndex playerIndex API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0));
@property (readonly, nonatomic, strong) GCControllerLiveInput * _Nonnull input API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@property (readonly, copy, nonatomic, nullable) GCDeviceBattery *battery API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic, strong) GCPhysicalInputProfile * _Nonnull physicalInputProfile API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic, strong, nullable) GCGamepad *gamepad API_DEPRECATED("No longer supported.", ios(7.0, 10.0), macos(10.9, 10.12), tvos(7.0, 10.0));
@property (readonly, nonatomic, strong, nullable) GCMicroGamepad *microGamepad API_AVAILABLE(ios(10.0), macos(10.12), tvos(9.0));
@property (readonly, nonatomic, strong, nullable) GCExtendedGamepad *extendedGamepad API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0));
@property (readonly, nonatomic, strong, nullable) GCMotion *motion API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0));
@property (readonly, retain, nonatomic, nullable) GCDeviceLight *light API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, retain, nonatomic, nullable) GCDeviceHaptics *haptics API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
+ (BOOL)supportsHIDDevice:(nonnull IOHIDDeviceRef)device API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
#endif
@end

@interface GCController(Snapshot)
@property (readonly, getter=isSnapshot) BOOL snapshot API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
- (nonnull GCController *)capture API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
+ (nonnull GCController *)controllerWithMicroGamepad API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
+ (nonnull GCController *)controllerWithExtendedGamepad API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

@interface GCController(Discovery)
+ (void)startWirelessControllerDiscoveryWithCompletionHandler:(nullable void (^)(void))completionHandler API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
+ (void)stopWirelessControllerDiscovery API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
@end

#ifdef __cplusplus
}
#endif
