#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) UNAuthorizationStatus : NSInteger;
typedef enum UNAuthorizationStatus UNAuthorizationStatus;

/// Whether the program may show notifications.
enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) UNAuthorizationStatus : NSInteger {
    /// The user hasn't been asked.
    UNAuthorizationStatusNotDetermined = 0,
    /// The user said no.
    UNAuthorizationStatusDenied,
    /// The user said yes.
    UNAuthorizationStatusAuthorized,
    /// Only quietly, until the user decides.
    UNAuthorizationStatusProvisional API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)),
    /// For a short time, as an app clip.
    UNAuthorizationStatusEphemeral API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos)
};
enum __attribute__((enum_extensibility(open))) UNShowPreviewsSetting : NSInteger;
typedef enum UNShowPreviewsSetting UNShowPreviewsSetting;

/// When the text of notifications is shown.
enum API_AVAILABLE(macos(10.14), ios(11.0)) API_UNAVAILABLE(watchos, tvos) UNShowPreviewsSetting : NSInteger {
    /// Always.
    UNShowPreviewsSettingAlways,
    /// When the device is unlocked.
    UNShowPreviewsSettingWhenAuthenticated,
    /// Never.
    UNShowPreviewsSettingNever
};
enum __attribute__((enum_extensibility(open))) UNNotificationSetting : NSInteger;
typedef enum UNNotificationSetting UNNotificationSetting;

/// Whether one thing about notifications is on.
enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) UNNotificationSetting : NSInteger {
    /// The program or the device doesn't have it.
    UNNotificationSettingNotSupported = 0,
    /// It is off.
    UNNotificationSettingDisabled,
    /// It is on.
    UNNotificationSettingEnabled
};
enum __attribute__((enum_extensibility(open))) UNAlertStyle : NSInteger;
typedef enum UNAlertStyle UNAlertStyle;

/// How notifications are shown on the screen.
enum API_AVAILABLE(macos(10.14), ios(10.0)) API_UNAVAILABLE(watchos, tvos) UNAlertStyle : NSInteger {
    /// Not at all.
    UNAlertStyleNone = 0,
    /// They go away by themselves.
    UNAlertStyleBanner,
    /// They stay until the user does something.
    UNAlertStyleAlert
};

/// What the user has set for the program's notifications.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNNotificationSettings : NSObject <NSCopying, NSSecureCoding>
/// Whether the program may show them.
@property (readonly, atomic) UNAuthorizationStatus authorizationStatus;
/// Whether they can be heard.
@property (readonly, atomic) UNNotificationSetting soundSetting API_UNAVAILABLE(tvos);
/// Whether the icon can have a number.
@property (readonly, atomic) UNNotificationSetting badgeSetting API_UNAVAILABLE(watchos);
/// Whether they are shown on the screen.
@property (readonly, atomic) UNNotificationSetting alertSetting API_UNAVAILABLE(tvos);
/// Whether they are listed.
@property (readonly, atomic) UNNotificationSetting notificationCenterSetting API_UNAVAILABLE(tvos);
/// Whether they are shown while the device is locked.
@property (readonly, atomic) UNNotificationSetting lockScreenSetting API_UNAVAILABLE(tvos, watchos);
/// Whether they are shown in a car.
@property (readonly, atomic) UNNotificationSetting carPlaySetting API_UNAVAILABLE(macos, tvos, watchos);
/// How they are shown on the screen.
@property (readonly, atomic) UNAlertStyle alertStyle API_UNAVAILABLE(tvos, watchos);
/// When their text is shown.
@property (readonly, atomic) UNShowPreviewsSetting showPreviewsSetting API_AVAILABLE(ios(11.0), macos(10.14)) API_UNAVAILABLE(tvos, watchos);
/// Whether critical ones are always heard.
@property (readonly, atomic) UNNotificationSetting criticalAlertSetting API_AVAILABLE(ios(12.0), macos(10.14), watchos(5.0)) API_UNAVAILABLE(tvos);
/// Whether the program has settings of its own for them.
@property (readonly, atomic) BOOL providesAppNotificationSettings API_AVAILABLE(ios(12.0), macos(10.14), watchos(5.0)) API_UNAVAILABLE(tvos);
/// Whether they can be read aloud.
@property (readonly, atomic) UNNotificationSetting announcementSetting API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos);
/// Whether those that matter now may always disturb.
@property (readonly, atomic) UNNotificationSetting timeSensitiveSetting API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos);
/// Whether they are collected and shown at set times.
@property (readonly, atomic) UNNotificationSetting scheduledDeliverySetting API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos);
/// Whether messages from people are treated as such.
@property (readonly, atomic) UNNotificationSetting directMessagesSetting API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos);
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
