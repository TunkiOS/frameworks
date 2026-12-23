#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <UserNotifications/UNNotificationContent.h>

@class INSendMessageIntent;

#ifdef __cplusplus
extern "C" {
#endif

/// Says who a notification is from, and gives its text with styles.
API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationAttributedMessageContext : NSObject <UNNotificationContentProviding>
/// Makes a context from a message that was sent.
+ (nonnull instancetype)contextWithSendMessageIntent:(nonnull INSendMessageIntent *)sendMessageIntent attributedContent:(nonnull NSAttributedString *)attributedContent;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
