#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) UNAuthorizationStatus : NSInteger;
typedef enum UNAuthorizationStatus UNAuthorizationStatus;

enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) UNAuthorizationStatus : NSInteger {
    UNAuthorizationStatusNotDetermined = 0,
    UNAuthorizationStatusDenied,
    UNAuthorizationStatusAuthorized,
    UNAuthorizationStatusProvisional API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)),
    UNAuthorizationStatusEphemeral API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos)
};
enum __attribute__((enum_extensibility(open))) UNShowPreviewsSetting : NSInteger;
typedef enum UNShowPreviewsSetting UNShowPreviewsSetting;

enum API_AVAILABLE(macos(10.14), ios(11.0)) API_UNAVAILABLE(watchos, tvos) UNShowPreviewsSetting : NSInteger {
    UNShowPreviewsSettingAlways,
    UNShowPreviewsSettingWhenAuthenticated,
    UNShowPreviewsSettingNever
};
enum __attribute__((enum_extensibility(open))) UNNotificationSetting : NSInteger;
typedef enum UNNotificationSetting UNNotificationSetting;

enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) UNNotificationSetting : NSInteger {
    UNNotificationSettingNotSupported = 0,
    UNNotificationSettingDisabled,
    UNNotificationSettingEnabled
};
enum __attribute__((enum_extensibility(open))) UNAlertStyle : NSInteger;
typedef enum UNAlertStyle UNAlertStyle;

enum API_AVAILABLE(macos(10.14), ios(10.0)) API_UNAVAILABLE(watchos, tvos) UNAlertStyle : NSInteger {
    UNAlertStyleNone = 0,
    UNAlertStyleBanner,
    UNAlertStyleAlert
};

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNNotificationSettings : NSObject <NSCopying, NSSecureCoding>
@property (readonly, atomic) UNAuthorizationStatus authorizationStatus;
@property (readonly, atomic) UNNotificationSetting soundSetting API_UNAVAILABLE(tvos);
@property (readonly, atomic) UNNotificationSetting badgeSetting API_UNAVAILABLE(watchos);
@property (readonly, atomic) UNNotificationSetting alertSetting API_UNAVAILABLE(tvos);
@property (readonly, atomic) UNNotificationSetting notificationCenterSetting API_UNAVAILABLE(tvos);
@property (readonly, atomic) UNNotificationSetting lockScreenSetting API_UNAVAILABLE(tvos, watchos);
@property (readonly, atomic) UNNotificationSetting carPlaySetting API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, atomic) UNAlertStyle alertStyle API_UNAVAILABLE(tvos, watchos);
@property (readonly, atomic) UNShowPreviewsSetting showPreviewsSetting API_AVAILABLE(ios(11.0), macos(10.14)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, atomic) UNNotificationSetting criticalAlertSetting API_AVAILABLE(ios(12.0), macos(10.14), watchos(5.0)) API_UNAVAILABLE(tvos);
@property (readonly, atomic) BOOL providesAppNotificationSettings API_AVAILABLE(ios(12.0), macos(10.14), watchos(5.0)) API_UNAVAILABLE(tvos);
@property (readonly, atomic) UNNotificationSetting announcementSetting API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos);
@property (readonly, atomic) UNNotificationSetting timeSensitiveSetting API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos);
@property (readonly, atomic) UNNotificationSetting scheduledDeliverySetting API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos);
@property (readonly, atomic) UNNotificationSetting directMessagesSetting API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos);
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
