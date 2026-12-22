#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationRequest;

#ifdef __cplusplus
extern "C" {
#endif

/// A notification that was shown.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNNotification : NSObject <NSCopying, NSSecureCoding>
/// When it was.
@property (readonly, copy, atomic) NSDate * _Nonnull date;
/// What was asked for.
@property (readonly, copy, atomic) UNNotificationRequest * _Nonnull request;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
