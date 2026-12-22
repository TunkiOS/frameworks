#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotification;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const UNNotificationDefaultActionIdentifier API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
extern NSString *const UNNotificationDismissActionIdentifier API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationResponse : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic) UNNotification * _Nonnull notification;
@property (readonly, copy, atomic) NSString * _Nonnull actionIdentifier;
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNTextInputNotificationResponse : UNNotificationResponse
@property (readonly, copy, atomic) NSString * _Nonnull userText;
@end

#ifdef __cplusplus
}
#endif
