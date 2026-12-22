#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotification;

#ifdef __cplusplus
extern "C" {
#endif

/// The user opened the notification.
extern NSString *const UNNotificationDefaultActionIdentifier API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
/// The user put the notification away.
extern NSString *const UNNotificationDismissActionIdentifier API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);

/// What the user did with a notification.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationResponse : NSObject <NSCopying, NSSecureCoding>
/// The notification.
@property (readonly, copy, atomic) UNNotification * _Nonnull notification;
/// The button, or one of the two identifiers above.
@property (readonly, copy, atomic) NSString * _Nonnull actionIdentifier;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

/// What the user answered to a notification.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNTextInputNotificationResponse : UNNotificationResponse
/// The text that was typed.
@property (readonly, copy, atomic) NSString * _Nonnull userText;
@end

#ifdef __cplusplus
}
#endif
