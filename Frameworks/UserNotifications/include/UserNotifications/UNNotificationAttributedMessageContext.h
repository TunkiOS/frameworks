#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <UserNotifications/UNNotificationContent.h>

@class INSendMessageIntent;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationAttributedMessageContext : NSObject <UNNotificationContentProviding>
+ (nonnull instancetype)contextWithSendMessageIntent:(nonnull INSendMessageIntent *)sendMessageIntent attributedContent:(nonnull NSAttributedString *)attributedContent;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
