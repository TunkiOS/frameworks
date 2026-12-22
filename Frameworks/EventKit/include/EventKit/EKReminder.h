#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <EventKit/EventKitDefines.h>
#import <EventKit/EKCalendarItem.h>

@class EKEventStore;
@class EKCalendar;
@class EKRecurrenceRule;
@class EKAlarm;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKReminder : EKCalendarItem
+ (nonnull EKReminder *)reminderWithEventStore:(nonnull EKEventStore *)eventStore;
@property (copy, nonatomic, nullable) NSDateComponents *startDateComponents;
@property (copy, nonatomic, nullable) NSDateComponents *dueDateComponents;
@property (getter=isCompleted, nonatomic) BOOL completed;
@property (copy, nonatomic, nullable) NSDate *completionDate;
@property (nonatomic) NSUInteger priority;
@end

#ifdef __cplusplus
}
#endif
