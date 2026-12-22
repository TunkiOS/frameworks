#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CLRegion;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNNotificationTrigger : NSObject <NSCopying, NSSecureCoding>
@property (readonly, atomic) BOOL repeats;
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNPushNotificationTrigger : UNNotificationTrigger
@end

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNTimeIntervalNotificationTrigger : UNNotificationTrigger
@property (readonly, atomic) NSTimeInterval timeInterval;
+ (nonnull instancetype)triggerWithTimeInterval:(NSTimeInterval)timeInterval repeats:(BOOL)repeats;
- (nullable NSDate *)nextTriggerDate;
@end

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0))
@interface UNCalendarNotificationTrigger : UNNotificationTrigger
@property (readonly, copy, atomic) NSDateComponents * _Nonnull dateComponents;
+ (nonnull instancetype)triggerWithDateMatchingComponents:(nonnull NSDateComponents *)dateComponents repeats:(BOOL)repeats;
- (nullable NSDate *)nextTriggerDate;
@end

API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos, tvos, macCatalyst, visionos)
@interface UNLocationNotificationTrigger : UNNotificationTrigger
@property (readonly, copy, atomic) CLRegion * _Nonnull region;
+ (nonnull instancetype)triggerWithRegion:(nonnull CLRegion *)region repeats:(BOOL)repeats API_AVAILABLE(watchos(8.0));
@end

#ifdef __cplusplus
}
#endif
