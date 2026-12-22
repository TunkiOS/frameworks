#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@interface NSString(UNUserNotificationCenterSupport)
+ (nonnull NSString *)localizedUserNotificationStringForKey:(nonnull NSString *)key arguments:(nullable NSArray *)arguments API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
@end
