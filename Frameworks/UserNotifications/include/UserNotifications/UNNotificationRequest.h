#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationContent;
@class UNNotificationTrigger;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNNotificationRequest : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
@property (readonly, copy, atomic) UNNotificationContent * _Nonnull content;
@property (readonly, copy, atomic, nullable) UNNotificationTrigger *trigger;
+ (nonnull instancetype)requestWithIdentifier:(nonnull NSString *)identifier content:(nonnull UNNotificationContent *)content trigger:(nullable UNNotificationTrigger *)trigger;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
