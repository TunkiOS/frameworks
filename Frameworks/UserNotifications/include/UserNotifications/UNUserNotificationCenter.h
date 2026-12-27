#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotification;
@class UNNotificationAttachment;
@class UNNotificationCategory;
@class UNNotificationContent;
@class UNNotificationRequest;
@class UNNotificationResponse;
@class UNNotificationSettings;
@protocol UNUserNotificationCenterDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) UNAuthorizationOptions : NSUInteger;
typedef enum UNAuthorizationOptions UNAuthorizationOptions;

/// What to ask the user for.
enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) UNAuthorizationOptions : NSUInteger {
    /// A number on the icon.
    UNAuthorizationOptionBadge = (1 << 0),
    /// Sounds.
    UNAuthorizationOptionSound = (1 << 1),
    /// Notifications on the screen.
    UNAuthorizationOptionAlert = (1 << 2),
    /// Notifications in a car.
    UNAuthorizationOptionCarPlay = (1 << 3),
    /// Sounds that nothing turns off. This needs an entitlement.
    UNAuthorizationOptionCriticalAlert API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) = (1 << 4),
    /// A button that opens the program's own settings.
    UNAuthorizationOptionProvidesAppNotificationSettings API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) = (1 << 5),
    /// Quiet notifications, without asking the user now.
    UNAuthorizationOptionProvisional API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) = (1 << 6),
    /// Reading aloud, which no longer has to be asked for.
    UNAuthorizationOptionAnnouncement API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 7.0)) API_UNAVAILABLE(macos, tvos) = (1 << 7),
    /// Notifications that matter now, which need an entitlement instead.
    UNAuthorizationOptionTimeSensitive API_DEPRECATED("No longer supported.", ios(15.0, 15.0), watchos(8.0, 8.0), macos(12.0, 12.0), tvos(15.0, 15.0)) = (1 << 8)
};
/// No options.
static const UNAuthorizationOptions UNAuthorizationOptionNone API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.") = (UNAuthorizationOptions)0;

/// Shows the program's notifications, and keeps what is still to come.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNUserNotificationCenter : NSObject
/// Is told of notifications and of what the user does with them. It has to be set before the program has finished launching.
@property (atomic, weak, nullable) id<UNUserNotificationCenterDelegate> delegate;
/// Whether the device shows notifications with views of the program's.
@property (readonly, atomic) BOOL supportsContentExtensions;
/// The program's center.
+ (nonnull UNUserNotificationCenter *)currentNotificationCenter;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Asks the user, unless that was done before. The handler is told whether it is allowed.
- (void)requestAuthorizationWithOptions:(UNAuthorizationOptions)options completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler;
/// Sets the kinds of notifications that the program has.
- (void)setNotificationCategories:(nonnull NSSet<UNNotificationCategory *> *)categories API_UNAVAILABLE(tvos);
/// Finds the kinds of notifications that the program has.
- (void)getNotificationCategoriesWithCompletionHandler:(nonnull void (^)(NSSet<UNNotificationCategory *> * _Nonnull))completionHandler API_UNAVAILABLE(tvos);
/// Finds what the user has set.
- (void)getNotificationSettingsWithCompletionHandler:(nonnull void (^)(UNNotificationSettings * _Nonnull))completionHandler;
/// Shows a notification, now or when its trigger goes off.
- (void)addNotificationRequest:(nonnull UNNotificationRequest *)request withCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler;
/// Finds the requests that are still to come.
- (void)getPendingNotificationRequestsWithCompletionHandler:(nonnull void (^)(NSArray<UNNotificationRequest *> * _Nonnull))completionHandler;
/// Takes back some of the requests that are still to come.
- (void)removePendingNotificationRequestsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers;
/// Takes back all requests that are still to come.
- (void)removeAllPendingNotificationRequests;
/// Finds the notifications that are still listed.
- (void)getDeliveredNotificationsWithCompletionHandler:(nonnull void (^)(NSArray<UNNotification *> * _Nonnull))completionHandler API_UNAVAILABLE(tvos);
/// Removes some notifications from the list.
- (void)removeDeliveredNotificationsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers API_UNAVAILABLE(tvos);
/// Removes all of the program's notifications from the list.
- (void)removeAllDeliveredNotifications API_UNAVAILABLE(tvos);
/// Sets the number on the program's icon. 0 removes it.
- (void)setBadgeCount:(NSInteger)newBadgeCount withCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) UNNotificationPresentationOptions : NSUInteger;
typedef enum UNNotificationPresentationOptions UNNotificationPresentationOptions;

/// How to show a notification while the program is in use.
enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) UNNotificationPresentationOptions : NSUInteger {
    /// Set the number on the icon.
    UNNotificationPresentationOptionBadge = (1 << 0),
    /// Play its sound.
    UNNotificationPresentationOptionSound = (1 << 1),
    /// Show it. The two below have taken its place.
    UNNotificationPresentationOptionAlert API_DEPRECATED("No longer supported.", macos(10.14, 11.0), ios(10.0, 14.0), watchos(3.0, 7.0), tvos(10.0, 14.0)) = (1 << 2),
    /// Add it to the list.
    UNNotificationPresentationOptionList API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = (1 << 3),
    /// Show it on the screen.
    UNNotificationPresentationOptionBanner API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = (1 << 4)
};
/// No options: the notification isn't shown.
static const UNNotificationPresentationOptions UNNotificationPresentationOptionNone API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.") = (UNNotificationPresentationOptions)0;

/// Is told of notifications.
API_AVAILABLE(ios(10.0), macos(10.14), tvos(10.0), watchos(3.0))
@protocol UNUserNotificationCenterDelegate <NSObject>
@optional
/// One came while the program is in use. The handler takes how to show it.
- (void)userNotificationCenter:(nonnull UNUserNotificationCenter *)center willPresentNotification:(nonnull UNNotification *)notification withCompletionHandler:(nonnull void (^)(UNNotificationPresentationOptions))completionHandler API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0));
/// The user did something with one. The handler must be called at the end.
- (void)userNotificationCenter:(nonnull UNUserNotificationCenter *)center didReceiveNotificationResponse:(nonnull UNNotificationResponse *)response withCompletionHandler:(nonnull void (^)(void))completionHandler API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
/// The user wants to see the program's own settings, for one notification or for all.
- (void)userNotificationCenter:(nonnull UNUserNotificationCenter *)center openSettingsForNotification:(nullable UNNotification *)notification API_AVAILABLE(macos(10.14), ios(12.0)) API_UNAVAILABLE(watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
