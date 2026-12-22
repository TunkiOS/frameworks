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

/// A controller was connected.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCControllerDidConnectNotification API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
/// A controller is gone.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCControllerDidDisconnectNotification API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
/// Another controller is being used.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCControllerDidBecomeCurrentNotification API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// A controller is no longer the one being used.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCControllerDidStopBeingCurrentNotification API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The user has given buttons other meanings.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCControllerUserCustomizationsDidChangeNotification API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
enum __attribute__((enum_extensibility(open))) GCControllerPlayerIndex : NSInteger;
typedef enum GCControllerPlayerIndex GCControllerPlayerIndex;

/// Which player a controller belongs to.
enum API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0)) GCControllerPlayerIndex : NSInteger {
    /// None.
    GCControllerPlayerIndexUnset API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0)) = -1,
    /// The first.
    GCControllerPlayerIndex1 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) = 0,
    /// The second.
    GCControllerPlayerIndex2 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)),
    /// The third.
    GCControllerPlayerIndex3 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)),
    /// The fourth.
    GCControllerPlayerIndex4 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0))
};

/// A game controller.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCController : NSObject <GCDevice>
/// All that are connected.
+ (nonnull NSArray<GCController *> *)controllers API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
/// The one that was used last.
@property (readonly, atomic, strong, class, nullable) GCController *current API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Called when the menu button is pressed.
@property (copy, nonatomic, nullable) void (^controllerPausedHandler)(GCController * _Nonnull) API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.9, 10.15), tvos(9.0, 13.0));
/// Whether input arrives while the program isn't in front.
@property (readwrite, nonatomic, class) BOOL shouldMonitorBackgroundEvents API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5));
/// Whether the controller is fixed to this device.
@property (readonly, getter=isAttachedToDevice, nonatomic) BOOL attachedToDevice API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0));
/// Which player it belongs to. Some controllers show that.
@property (nonatomic) GCControllerPlayerIndex playerIndex API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0));
/// All of its parts.
@property (readonly, nonatomic, strong) GCControllerLiveInput * _Nonnull input API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
/// Its battery, if that is known.
@property (readonly, copy, nonatomic, nullable) GCDeviceBattery *battery API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// All of its parts, by their names.
@property (readonly, nonatomic, strong) GCPhysicalInputProfile * _Nonnull physicalInputProfile API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Its parts as an older kind of gamepad.
@property (readonly, nonatomic, strong, nullable) GCGamepad *gamepad API_DEPRECATED("No longer supported.", ios(7.0, 10.0), macos(10.9, 10.12), tvos(7.0, 10.0));
/// Its parts as a small gamepad.
@property (readonly, nonatomic, strong, nullable) GCMicroGamepad *microGamepad API_AVAILABLE(ios(10.0), macos(10.12), tvos(9.0));
/// Its parts as a gamepad with two sticks.
@property (readonly, nonatomic, strong, nullable) GCExtendedGamepad *extendedGamepad API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0));
/// How it is moved, if it can tell.
@property (readonly, nonatomic, strong, nullable) GCMotion *motion API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0));
/// Its light, if it has one that can be set.
@property (readonly, retain, nonatomic, nullable) GCDeviceLight *light API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// What shakes it, if anything does.
@property (readonly, retain, nonatomic, nullable) GCDeviceHaptics *haptics API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
/// Whether a device is one that this framework uses.
+ (BOOL)supportsHIDDevice:(nonnull IOHIDDeviceRef)device API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
#endif
@end

/// States of controllers that no longer change.
@interface GCController(Snapshot)
/// Whether this is such a state.
@property (readonly, getter=isSnapshot) BOOL snapshot API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
/// The controller as it is now.
- (nonnull GCController *)capture API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
/// Makes a small gamepad whose values the program sets.
+ (nonnull GCController *)controllerWithMicroGamepad API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
/// Makes a gamepad with two sticks whose values the program sets.
+ (nonnull GCController *)controllerWithExtendedGamepad API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

/// Finding controllers.
@interface GCController(Discovery)
/// Starts to look for new controllers. The handler is called when that ends.
+ (void)startWirelessControllerDiscoveryWithCompletionHandler:(nullable void (^)(void))completionHandler API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
/// Stops looking for new controllers.
+ (void)stopWirelessControllerDiscovery API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0));
@end

#ifdef __cplusplus
}
#endif
