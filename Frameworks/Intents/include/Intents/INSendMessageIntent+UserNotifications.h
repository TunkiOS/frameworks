#pragma once
#include <os/availability.h>
#import <Intents/INSendMessageIntent.h>
#import <UserNotifications/UNNotificationContent.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Requests to send message as notifications.
API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@interface INSendMessageIntent(UserNotifications) <UNNotificationContentProviding>
@end

#ifdef __cplusplus
}
#endif
