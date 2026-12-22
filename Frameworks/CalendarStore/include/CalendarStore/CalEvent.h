#pragma once
#include <os/availability.h>
#import <CalendarStore/CalCalendarItem.h>

@class CalRecurrenceRule;

@interface CalEvent : CalCalendarItem
+ (id)event API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (nonatomic) BOOL isAllDay API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy, nonatomic) NSString *location API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy, nonatomic) CalRecurrenceRule *recurrenceRule API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy, nonatomic) NSDate *startDate API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (copy, nonatomic) NSDate *endDate API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly, copy, nonatomic) NSArray *attendees API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly, nonatomic) BOOL isDetached API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly, copy, nonatomic) NSDate *occurrence API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@end
