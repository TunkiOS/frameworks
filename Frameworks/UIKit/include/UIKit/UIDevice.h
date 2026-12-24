#pragma once
#import <Foundation/Foundation.h>
#import <UIKit/UIOrientation.h>
#import <UIKit/UIInterface.h>

NS_ASSUME_NONNULL_BEGIN

@class UIDevice;

/// Whether the device runs on its battery or is charging.
typedef NS_ENUM(NSInteger, UIDeviceBatteryState) {
    /// Not known, or not being watched.
    UIDeviceBatteryStateUnknown,
    /// Running on the battery.
    UIDeviceBatteryStateUnplugged,
    /// Plugged in and charging.
    UIDeviceBatteryStateCharging,
    /// Plugged in and full.
    UIDeviceBatteryStateFull,
} NS_SWIFT_NAME(UIDevice.BatteryState);

/// The device the app runs on: its kind, its system, and what its sensors
/// report. Sensors that are not there report the documented "unknown"
/// values.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UIDevice : NSObject

/// The device the app runs on.
@property (class, nonatomic, readonly) UIDevice *currentDevice NS_SWIFT_NAME(current) API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// The device's name; the same as its model.
@property (nonatomic, readonly, strong) NSString *name API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The kind of device, such as "iPad".
@property (nonatomic, readonly, strong) NSString *model API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The kind of device, in the user's language.
@property (nonatomic, readonly, strong) NSString *localizedModel API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The operating system's name.
@property (nonatomic, readonly, strong) NSString *systemName API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The operating system's version, such as "27.0".
@property (nonatomic, readonly, strong) NSString *systemVersion API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Which way up the device is, as the platform layer reports it; unknown until it does.
@property (nonatomic, readonly) UIDeviceOrientation orientation API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// An identifier for this app's vendor on this device, kept for the life of the process.
@property (nullable, nonatomic, readonly, strong) NSUUID *identifierForVendor API_AVAILABLE(ios(6.0), macCatalyst(13.1));

/// Whether orientation changes are being reported.
@property (nonatomic, readonly, getter=isGeneratingDeviceOrientationNotifications) BOOL generatesDeviceOrientationNotifications API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Starts reporting orientation changes; calls nest.
- (void)beginGeneratingDeviceOrientationNotifications API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Stops reporting them once every begin has been matched.
- (void)endGeneratingDeviceOrientationNotifications API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// Whether the battery is being watched.
@property (nonatomic, getter=isBatteryMonitoringEnabled) BOOL batteryMonitoringEnabled API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The battery's state; unknown while not watched or when there is no battery.
@property (nonatomic, readonly) UIDeviceBatteryState batteryState API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The charge from 0 to 1, or -1 when not known.
@property (nonatomic, readonly) float batteryLevel API_AVAILABLE(ios(3.0), macCatalyst(13.1));

/// Whether the proximity sensor is on; it stays off on a device without one.
@property (nonatomic, getter=isProximityMonitoringEnabled) BOOL proximityMonitoringEnabled API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Whether something is close to the sensor; always NO without one.
@property (nonatomic, readonly) BOOL proximityState API_AVAILABLE(ios(3.0), macCatalyst(13.1));

/// Whether apps can run in the background.
@property (nonatomic, readonly, getter=isMultitaskingSupported) BOOL multitaskingSupported API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// The kind of interface the device has.
@property (nonatomic, readonly) UIUserInterfaceIdiom userInterfaceIdiom API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// Plays a key click; nothing is played here.
- (void)playInputClick API_AVAILABLE(ios(4.2), macCatalyst(13.1));

/// Sets what a platform layer knows of the device: its model, system name and
/// version, and idiom.
- (void)_compatConfigureWithModel:(NSString *)model systemName:(NSString *)systemName systemVersion:(NSString *)systemVersion idiom:(UIUserInterfaceIdiom)idiom;
/// Reports a new orientation, posting the change while notifications are on.
- (void)_compatSetOrientation:(UIDeviceOrientation)orientation;

@end

/// The current device's interface idiom, as `userInterfaceIdiom` gives it.
static inline UIUserInterfaceIdiom UI_USER_INTERFACE_IDIOM(void) API_DEPRECATED("Use -[UIDevice userInterfaceIdiom] directly.", ios(2.0, 13.0), tvos(9.0, 11.0)) API_UNAVAILABLE(visionos, watchos) {
    return [[UIDevice currentDevice] userInterfaceIdiom];
}

/// An input view that wants key clicks.
NS_SWIFT_UI_ACTOR
@protocol UIInputViewAudioFeedback <NSObject>
@optional
/// Whether `playInputClick` plays while this view is shown.
@property (nonatomic, readonly) BOOL enableInputClicksWhenVisible;
@end

/// Posted as the device turns.
extern NSNotificationName const UIDeviceOrientationDidChangeNotification NS_SWIFT_NAME(UIDevice.orientationDidChangeNotification);
/// Posted as the battery starts or stops charging.
extern NSNotificationName const UIDeviceBatteryStateDidChangeNotification NS_SWIFT_NAME(UIDevice.batteryStateDidChangeNotification) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Posted as the charge changes.
extern NSNotificationName const UIDeviceBatteryLevelDidChangeNotification NS_SWIFT_NAME(UIDevice.batteryLevelDidChangeNotification) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Posted as something comes close to or leaves the proximity sensor.
extern NSNotificationName const UIDeviceProximityStateDidChangeNotification NS_SWIFT_NAME(UIDevice.proximityStateDidChangeNotification) API_AVAILABLE(ios(3.0), macCatalyst(13.1));

NS_ASSUME_NONNULL_END
