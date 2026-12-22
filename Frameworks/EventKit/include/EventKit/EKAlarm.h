#pragma once
#include <os/availability.h>
#import <EventKit/EventKitDefines.h>
#import <EventKit/EKObject.h>
#import <EventKit/EKTypes.h>

@class EKCalendarItem;
@class EKStructuredLocation;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKAlarm : EKObject <NSCopying>
+ (nonnull EKAlarm *)alarmWithAbsoluteDate:(nonnull NSDate *)date;
+ (nonnull EKAlarm *)alarmWithRelativeOffset:(NSTimeInterval)offset;
@property (nonatomic) NSTimeInterval relativeOffset;
@property (copy, nonatomic, nullable) NSDate *absoluteDate;
@property (copy, nonatomic, nullable) EKStructuredLocation *structuredLocation;
@property (nonatomic) EKAlarmProximity proximity;
@property (readonly, nonatomic) EKAlarmType type API_AVAILABLE(macos(10.8));
@property (copy, nonatomic, nullable) NSString *emailAddress API_AVAILABLE(macos(10.8));
@property (copy, nonatomic, nullable) NSString *soundName API_AVAILABLE(macos(10.8));
@property (copy, nonatomic, nullable) NSURL *url API_DEPRECATED("No longer supported.", macos(10.8, 10.9));
@end

#ifdef __cplusplus
}
#endif
