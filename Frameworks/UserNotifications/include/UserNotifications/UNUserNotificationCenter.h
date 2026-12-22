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

enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) UNAuthorizationOptions : NSUInteger {
    UNAuthorizationOptionBadge = (1 << 0),
    UNAuthorizationOptionSound = (1 << 1),
    UNAuthorizationOptionAlert = (1 << 2),
    UNAuthorizationOptionCarPlay = (1 << 3),
    UNAuthorizationOptionCriticalAlert API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) = (1 << 4),
    UNAuthorizationOptionProvidesAppNotificationSettings API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) = (1 << 5),
    UNAuthorizationOptionProvisional API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) = (1 << 6),
    UNAuthorizationOptionAnnouncement API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 7.0)) API_UNAVAILABLE(macos, tvos) = (1 << 7),
    UNAuthorizationOptionTimeSensitive API_DEPRECATED("No longer supported.", ios(15.0, 15.0), watchos(8.0, 8.0), macos(12.0, 12.0), tvos(15.0, 15.0)) = (1 << 8)
};
static const UNAuthorizationOptions UNAuthorizationOptionNone API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.") = 0;

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNUserNotificationCenter : NSObject
@property (atomic, weak, nullable) id<UNUserNotificationCenterDelegate> delegate;
@property (readonly, atomic) BOOL supportsContentExtensions;
+ (nonnull UNUserNotificationCenter *)currentNotificationCenter;
- (nonnull instancetype)init __attribute__((unavailable));
- (void)requestAuthorizationWithOptions:(UNAuthorizationOptions)options completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler;
- (void)setNotificationCategories:(nonnull NSSet<UNNotificationCategory *> *)categories API_UNAVAILABLE(tvos);
- (void)getNotificationCategoriesWithCompletionHandler:(nonnull void (^)(NSSet<UNNotificationCategory *> * _Nonnull))completionHandler API_UNAVAILABLE(tvos);
- (void)getNotificationSettingsWithCompletionHandler:(nonnull void (^)(UNNotificationSettings * _Nonnull))completionHandler;
- (void)addNotificationRequest:(nonnull UNNotificationRequest *)request withCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler;
- (void)getPendingNotificationRequestsWithCompletionHandler:(nonnull void (^)(NSArray<UNNotificationRequest *> * _Nonnull))completionHandler;
- (void)removePendingNotificationRequestsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers;
- (void)removeAllPendingNotificationRequests;
- (void)getDeliveredNotificationsWithCompletionHandler:(nonnull void (^)(NSArray<UNNotification *> * _Nonnull))completionHandler API_UNAVAILABLE(tvos);
- (void)removeDeliveredNotificationsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers API_UNAVAILABLE(tvos);
- (void)removeAllDeliveredNotifications API_UNAVAILABLE(tvos);
- (void)setBadgeCount:(NSInteger)newBadgeCount withCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) UNNotificationPresentationOptions : NSUInteger;
typedef enum UNNotificationPresentationOptions UNNotificationPresentationOptions;

enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) UNNotificationPresentationOptions : NSUInteger {
    UNNotificationPresentationOptionBadge = (1 << 0),
    UNNotificationPresentationOptionSound = (1 << 1),
    UNNotificationPresentationOptionAlert API_DEPRECATED("No longer supported.", macos(10.14, 11.0), ios(10.0, 14.0), watchos(3.0, 7.0), tvos(10.0, 14.0)) = (1 << 2),
    UNNotificationPresentationOptionList API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = (1 << 3),
    UNNotificationPresentationOptionBanner API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = (1 << 4)
};
static const UNNotificationPresentationOptions UNNotificationPresentationOptionNone API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.") = 0;

API_AVAILABLE(ios(10.0), macos(10.14), tvos(10.0), watchos(3.0))
@protocol UNUserNotificationCenterDelegate <NSObject>
@optional
- (void)userNotificationCenter:(nonnull UNUserNotificationCenter *)center willPresentNotification:(nonnull UNNotification *)notification withCompletionHandler:(nonnull void (^)(UNNotificationPresentationOptions))completionHandler API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0));
- (void)userNotificationCenter:(nonnull UNUserNotificationCenter *)center didReceiveNotificationResponse:(nonnull UNNotificationResponse *)response withCompletionHandler:(nonnull void (^)(void))completionHandler API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
- (void)userNotificationCenter:(nonnull UNUserNotificationCenter *)center openSettingsForNotification:(nullable UNNotification *)notification API_AVAILABLE(macos(10.14), ios(12.0)) API_UNAVAILABLE(watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
