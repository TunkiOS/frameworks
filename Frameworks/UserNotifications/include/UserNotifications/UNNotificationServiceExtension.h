#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationRequest;
@class UNNotificationContent;

#ifdef __cplusplus
extern "C" {
#endif

/// The main object of an extension that changes notifications from a server before they are shown.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationServiceExtension : NSObject
/// Changes a notification, and gives the handler what to show.
- (void)didReceiveNotificationRequest:(nonnull UNNotificationRequest *)request withContentHandler:(nonnull void (^)(UNNotificationContent * _Nonnull))contentHandler;
/// There is no more time. The handler must be called now, or the notification is shown as it came.
- (void)serviceExtensionTimeWillExpire;
@end

#ifdef __cplusplus
}
#endif
