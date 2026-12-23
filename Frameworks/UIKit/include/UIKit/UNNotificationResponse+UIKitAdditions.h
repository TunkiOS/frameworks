#import <Foundation/Foundation.h>
#import <UserNotifications/UserNotifications.h>

@class UIScene;

NS_ASSUME_NONNULL_BEGIN

/// UIKit's addition to the response to a notification.
@interface UNNotificationResponse (UIKitAdditions)
/// The scene the notification is for; none until scenes receive notifications.
@property (nonatomic, readonly, nullable) UIScene *targetScene API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

NS_ASSUME_NONNULL_END
