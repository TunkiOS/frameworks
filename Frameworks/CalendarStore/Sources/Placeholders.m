// Placeholder bodies for what CalendarStore declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CalendarStore/CalendarStore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CalendarStore: %s is not implemented\n", name);
    abort();
}


@implementation CalAlarm
+ (id)alarm { Stop(__func__); }
- (void)setAcknowledged:(NSDate *)date { Stop(__func__); }
- (NSDate *)acknowledged { Stop(__func__); }
- (void)setRelatedTo:(NSString *)relatedTo { Stop(__func__); }
- (NSString *)relatedTo { Stop(__func__); }
- (NSString *)action { Stop(__func__); }
- (void)setAction:(NSString *)value { Stop(__func__); }
- (NSString *)sound { Stop(__func__); }
- (void)setSound:(NSString *)value { Stop(__func__); }
- (NSString *)emailAddress { Stop(__func__); }
- (void)setEmailAddress:(NSString *)value { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (void)setUrl:(NSURL *)value { Stop(__func__); }
- (NSTimeInterval)relativeTrigger { Stop(__func__); }
- (void)setRelativeTrigger:(NSTimeInterval)value { Stop(__func__); }
- (NSDate *)absoluteTrigger { Stop(__func__); }
- (void)setAbsoluteTrigger:(NSDate *)value { Stop(__func__); }
- (NSDate *)triggerDateRelativeTo:(NSDate *)date { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CalAttendee
- (NSURL *)address { Stop(__func__); }
- (NSString *)commonName { Stop(__func__); }
- (NSString *)status { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CalCalendar
+ (id)calendar { Stop(__func__); }
- (NSColor *)color { Stop(__func__); }
- (void)setColor:(NSColor *)value { Stop(__func__); }
- (NSString *)notes { Stop(__func__); }
- (void)setNotes:(NSString *)value { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (NSString *)uid { Stop(__func__); }
- (BOOL)isEditable { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CalCalendarItem
- (BOOL)hasAlarm { Stop(__func__); }
- (NSDate *)nextAlarmDate { Stop(__func__); }
- (CalCalendar *)calendar { Stop(__func__); }
- (void)setCalendar:(CalCalendar *)value { Stop(__func__); }
- (NSString *)notes { Stop(__func__); }
- (void)setNotes:(NSString *)value { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (void)setUrl:(NSURL *)value { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)uid { Stop(__func__); }
- (NSDate *)dateStamp { Stop(__func__); }
- (NSArray *)alarms { Stop(__func__); }
- (void)setAlarms:(NSArray *)value { Stop(__func__); }
- (void)addAlarm:(CalAlarm *)alarm { Stop(__func__); }
- (void)addAlarms:(NSArray *)alarms { Stop(__func__); }
- (void)removeAlarm:(CalAlarm *)alarm { Stop(__func__); }
- (void)removeAlarms:(NSArray *)alarms { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CalCalendarStore
+ (CalCalendarStore *)defaultCalendarStore { Stop(__func__); }
- (NSArray *)calendars { Stop(__func__); }
- (CalCalendar *)calendarWithUID:(NSString *)UID { Stop(__func__); }
- (BOOL)saveCalendar:(CalCalendar *)calendar error:(NSError * *)error { Stop(__func__); }
- (BOOL)removeCalendar:(CalCalendar *)calendar error:(NSError * *)error { Stop(__func__); }
- (NSArray *)eventsWithPredicate:(NSPredicate *)predicate { Stop(__func__); }
- (CalEvent *)eventWithUID:(NSString *)uid occurrence:(NSDate *)date { Stop(__func__); }
- (NSArray *)tasksWithPredicate:(NSPredicate *)predicate { Stop(__func__); }
- (CalTask *)taskWithUID:(NSString *)uid { Stop(__func__); }
- (BOOL)saveEvent:(CalEvent *)event span:(CalSpan)span error:(NSError * *)error { Stop(__func__); }
- (BOOL)removeEvent:(CalEvent *)event span:(CalSpan)span error:(NSError * *)error { Stop(__func__); }
- (BOOL)saveTask:(CalTask *)task error:(NSError * *)error { Stop(__func__); }
- (BOOL)removeTask:(CalTask *)task error:(NSError * *)error { Stop(__func__); }
+ (NSPredicate *)eventPredicateWithStartDate:(NSDate *)startDate endDate:(NSDate *)endDate calendars:(NSArray *)calendars { Stop(__func__); }
+ (NSPredicate *)eventPredicateWithStartDate:(NSDate *)startDate endDate:(NSDate *)endDate UID:(NSString *)UID calendars:(NSArray *)calendars { Stop(__func__); }
+ (NSPredicate *)taskPredicateWithCalendars:(NSArray *)calendars { Stop(__func__); }
+ (NSPredicate *)taskPredicateWithUncompletedTasks:(NSArray *)calendars { Stop(__func__); }
+ (NSPredicate *)taskPredicateWithUncompletedTasksDueBefore:(NSDate *)dueDate calendars:(NSArray *)calendars { Stop(__func__); }
+ (NSPredicate *)taskPredicateWithTasksCompletedSince:(NSDate *)completedSince calendars:(NSArray *)calendars { Stop(__func__); }
@end

@implementation CalEvent
+ (id)event { Stop(__func__); }
- (BOOL)isAllDay { Stop(__func__); }
- (void)setIsAllDay:(BOOL)value { Stop(__func__); }
- (NSString *)location { Stop(__func__); }
- (void)setLocation:(NSString *)value { Stop(__func__); }
- (CalRecurrenceRule *)recurrenceRule { Stop(__func__); }
- (void)setRecurrenceRule:(CalRecurrenceRule *)value { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (void)setStartDate:(NSDate *)value { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (void)setEndDate:(NSDate *)value { Stop(__func__); }
- (NSArray *)attendees { Stop(__func__); }
- (BOOL)isDetached { Stop(__func__); }
- (NSDate *)occurrence { Stop(__func__); }
@end

@implementation CalNthWeekDay
- (NSUInteger)dayOfTheWeek { Stop(__func__); }
- (NSInteger)weekNumber { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CalRecurrenceEnd
+ (id)recurrenceEndWithEndDate:(NSDate *)endDate { Stop(__func__); }
+ (id)recurrenceEndWithOccurrenceCount:(NSUInteger)occurrenceCount { Stop(__func__); }
- (BOOL)usesEndDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (NSUInteger)occurrenceCount { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CalRecurrenceRule
- (id)initDailyRecurrenceWithInterval:(NSUInteger)interval end:(CalRecurrenceEnd *)end { Stop(__func__); }
- (id)initWeeklyRecurrenceWithInterval:(NSUInteger)interval end:(CalRecurrenceEnd *)end { Stop(__func__); }
- (id)initWeeklyRecurrenceWithInterval:(NSUInteger)interval forDaysOfTheWeek:(NSArray *)days end:(CalRecurrenceEnd *)end { Stop(__func__); }
- (id)initMonthlyRecurrenceWithInterval:(NSUInteger)interval end:(CalRecurrenceEnd *)end { Stop(__func__); }
- (id)initMonthlyRecurrenceWithInterval:(NSUInteger)interval forDaysOfTheMonth:(NSArray *)monthDays end:(CalRecurrenceEnd *)end { Stop(__func__); }
- (id)initMonthlyRecurrenceWithInterval:(NSUInteger)interval forDayOfTheWeek:(NSUInteger)weekDay forWeekOfTheMonth:(NSInteger)monthWeek end:(CalRecurrenceEnd *)end { Stop(__func__); }
- (id)initYearlyRecurrenceWithInterval:(NSUInteger)interval end:(CalRecurrenceEnd *)end { Stop(__func__); }
- (id)initYearlyRecurrenceWithInterval:(NSUInteger)interval forMonthsOfTheYear:(NSArray *)months end:(CalRecurrenceEnd *)end { Stop(__func__); }
- (id)initYearlyRecurrenceWithInterval:(NSUInteger)interval forDayOfTheWeek:(NSUInteger)weekDay forWeekOfTheMonth:(NSInteger)monthWeek forMonthsOfTheYear:(NSArray *)months end:(CalRecurrenceEnd *)end { Stop(__func__); }
- (CalRecurrenceEnd *)recurrenceEnd { Stop(__func__); }
- (CalRecurrenceType)recurrenceType { Stop(__func__); }
- (NSUInteger)recurrenceInterval { Stop(__func__); }
- (NSUInteger)firstDayOfTheWeek { Stop(__func__); }
- (NSArray *)daysOfTheWeek { Stop(__func__); }
- (NSArray *)daysOfTheMonth { Stop(__func__); }
- (NSArray *)nthWeekDaysOfTheMonth { Stop(__func__); }
- (NSArray *)monthsOfTheYear { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CalTask
+ (id)task { Stop(__func__); }
- (NSDate *)dueDate { Stop(__func__); }
- (void)setDueDate:(NSDate *)value { Stop(__func__); }
- (CalPriority)priority { Stop(__func__); }
- (void)setPriority:(CalPriority)value { Stop(__func__); }
- (BOOL)isCompleted { Stop(__func__); }
- (void)setIsCompleted:(BOOL)value { Stop(__func__); }
- (NSDate *)completedDate { Stop(__func__); }
- (void)setCompletedDate:(NSDate *)value { Stop(__func__); }
@end
