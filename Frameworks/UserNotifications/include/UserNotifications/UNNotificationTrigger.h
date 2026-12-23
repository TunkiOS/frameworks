#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CLRegion;

#ifdef __cplusplus
extern "C" {
#endif

/// What makes a notification appear.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNNotificationTrigger : NSObject <NSCopying, NSSecureCoding>
/// Whether it goes off again and again.
@property (readonly, atomic) BOOL repeats;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

/// The notification came from a server.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNPushNotificationTrigger : UNNotificationTrigger
@end

/// Goes off after some time.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNTimeIntervalNotificationTrigger : UNNotificationTrigger
/// How many seconds after the request.
@property (readonly, atomic) NSTimeInterval timeInterval;
/// Makes a trigger. One that repeats needs at least a minute.
+ (nonnull instancetype)triggerWithTimeInterval:(NSTimeInterval)timeInterval repeats:(BOOL)repeats;
/// When it goes off next.
- (nullable NSDate *)nextTriggerDate;
@end

/// Goes off at a date or time.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNCalendarNotificationTrigger : UNNotificationTrigger
/// What the date must be like. What isn't set doesn't matter.
@property (readonly, copy, atomic) NSDateComponents * _Nonnull dateComponents;
/// Makes a trigger for dates that match.
+ (nonnull instancetype)triggerWithDateMatchingComponents:(nonnull NSDateComponents *)dateComponents repeats:(BOOL)repeats;
/// When it goes off next, or nil if it never does.
- (nullable NSDate *)nextTriggerDate;
@end

/// Goes off when the device enters or leaves a region.
API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos, macCatalyst, visionos)
@interface UNLocationNotificationTrigger : UNNotificationTrigger
/// The region.
@property (readonly, copy, atomic) CLRegion * _Nonnull region;
/// Makes a trigger for a region.
+ (nonnull instancetype)triggerWithRegion:(nonnull CLRegion *)region repeats:(BOOL)repeats API_AVAILABLE(watchos(8.0));
@end

#ifdef __cplusplus
}
#endif
