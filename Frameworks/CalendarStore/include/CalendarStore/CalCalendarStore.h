#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CalCalendar;
@class CalEvent;
@class CalTask;

typedef enum {
    CalSpanThisEvent,
    CalSpanFutureEvents,
    CalSpanAllEvents
} CalSpan API_DEPRECATED("No longer supported.", macos(10.5, 10.8));

@interface CalCalendarStore : NSObject
+ (CalCalendarStore *)defaultCalendarStore API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (NSArray *)calendars API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (CalCalendar *)calendarWithUID:(NSString *)UID API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (BOOL)saveCalendar:(CalCalendar *)calendar error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (BOOL)removeCalendar:(CalCalendar *)calendar error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (NSArray *)eventsWithPredicate:(NSPredicate *)predicate API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (CalEvent *)eventWithUID:(NSString *)uid occurrence:(NSDate *)date API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (NSArray *)tasksWithPredicate:(NSPredicate *)predicate API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (CalTask *)taskWithUID:(NSString *)uid API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (BOOL)saveEvent:(CalEvent *)event span:(CalSpan)span error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (BOOL)removeEvent:(CalEvent *)event span:(CalSpan)span error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (BOOL)saveTask:(CalTask *)task error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (BOOL)removeTask:(CalTask *)task error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
+ (NSPredicate *)eventPredicateWithStartDate:(NSDate *)startDate endDate:(NSDate *)endDate calendars:(NSArray *)calendars API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
+ (NSPredicate *)eventPredicateWithStartDate:(NSDate *)startDate endDate:(NSDate *)endDate UID:(NSString *)UID calendars:(NSArray *)calendars API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
+ (NSPredicate *)taskPredicateWithCalendars:(NSArray *)calendars API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
+ (NSPredicate *)taskPredicateWithUncompletedTasks:(NSArray *)calendars API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
+ (NSPredicate *)taskPredicateWithUncompletedTasksDueBefore:(NSDate *)dueDate calendars:(NSArray *)calendars API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
+ (NSPredicate *)taskPredicateWithTasksCompletedSince:(NSDate *)completedSince calendars:(NSArray *)calendars API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@end

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const CalCalendarsChangedNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalEventsChangedNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalTasksChangedNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalCalendarsChangedExternallyNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalEventsChangedExternallyNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalTasksChangedExternallyNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalInsertedRecordsKey;
extern NSString *const CalUpdatedRecordsKey;
extern NSString *const CalDeletedRecordsKey;
extern NSString *const CalSenderProcessIDKey API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern NSString *const CalUserUIDKey API_DEPRECATED("No longer supported.", macos(10.5, 10.8));

#ifdef __cplusplus
}
#endif
