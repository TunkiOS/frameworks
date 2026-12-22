#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationRequest;
@class UNNotificationContent;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(10.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationServiceExtension : NSObject
- (void)didReceiveNotificationRequest:(nonnull UNNotificationRequest *)request withContentHandler:(nonnull void (^)(UNNotificationContent * _Nonnull))contentHandler;
- (void)serviceExtensionTimeWillExpire;
@end

#ifdef __cplusplus
}
#endif
