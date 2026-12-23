#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

/// Text that is translated when a notification is shown.
@interface NSString(UNUserNotificationCenterSupport)
/// Looks up a key in the program's strings and fills in arguments, not now but when the notification is shown.
+ (nonnull NSString *)localizedUserNotificationStringForKey:(nonnull NSString *)key arguments:(nullable NSArray *)arguments API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
@end
