#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationContent;
@class UNNotificationTrigger;

#ifdef __cplusplus
extern "C" {
#endif

/// A notification, and when to show it.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNNotificationRequest : NSObject <NSCopying, NSSecureCoding>
/// What tells it from others. A new request takes the place of one with the same.
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
/// What to show.
@property (readonly, copy, atomic) UNNotificationContent * _Nonnull content;
/// When to show it, or nil for at once.
@property (readonly, copy, atomic, nullable) UNNotificationTrigger *trigger;
/// Makes a request.
+ (nonnull instancetype)requestWithIdentifier:(nonnull NSString *)identifier content:(nonnull UNNotificationContent *)content trigger:(nullable UNNotificationTrigger *)trigger;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
