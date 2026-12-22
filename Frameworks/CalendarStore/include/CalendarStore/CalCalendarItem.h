#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CalAlarm;
@class CalCalendar;

@interface CalCalendarItem : NSObject <NSCopying>
- (BOOL)hasAlarm API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (NSDate *)nextAlarmDate API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (retain) CalCalendar *calendar API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy) NSString *notes API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy) NSURL *url API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy) NSString *title API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly, copy) NSString *uid API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly, copy) NSDate *dateStamp API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy) NSArray *alarms API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (void)addAlarm:(CalAlarm *)alarm API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (void)addAlarms:(NSArray *)alarms API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (void)removeAlarm:(CalAlarm *)alarm API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (void)removeAlarms:(NSArray *)alarms API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@end
