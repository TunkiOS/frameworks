#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationRequest;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNNotification : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSDate * _Nonnull date;
@property (readonly, copy, atomic) UNNotificationRequest * _Nonnull request;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
