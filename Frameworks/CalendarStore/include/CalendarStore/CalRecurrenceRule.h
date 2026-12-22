#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@interface CalRecurrenceEnd : NSObject <NSCopying>
+ (id)recurrenceEndWithEndDate:(NSDate *)endDate API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
+ (id)recurrenceEndWithOccurrenceCount:(NSUInteger)occurrenceCount API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) BOOL usesEndDate API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSDate *endDate API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSUInteger occurrenceCount API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@end

@interface CalNthWeekDay : NSObject <NSCopying>
@property (readonly) NSUInteger dayOfTheWeek API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSInteger weekNumber API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@end

typedef enum {
    CalRecurrenceDaily,
    CalRecurrenceWeekly,
    CalRecurrenceMonthly,
    CalRecurrenceYearly
} CalRecurrenceType;

#ifdef __cplusplus
extern "C" {
#endif

extern const NSUInteger CalDefaultRecurrenceInterval API_DEPRECATED("No longer supported.", macos(10.5, 10.8));

@interface CalRecurrenceRule : NSObject <NSCopying>
- (id)initDailyRecurrenceWithInterval:(NSUInteger)interval end:(CalRecurrenceEnd *)end API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (id)initWeeklyRecurrenceWithInterval:(NSUInteger)interval end:(CalRecurrenceEnd *)end API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (id)initWeeklyRecurrenceWithInterval:(NSUInteger)interval forDaysOfTheWeek:(NSArray *)days end:(CalRecurrenceEnd *)end API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (id)initMonthlyRecurrenceWithInterval:(NSUInteger)interval end:(CalRecurrenceEnd *)end API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (id)initMonthlyRecurrenceWithInterval:(NSUInteger)interval forDaysOfTheMonth:(NSArray *)monthDays end:(CalRecurrenceEnd *)end API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (id)initMonthlyRecurrenceWithInterval:(NSUInteger)interval forDayOfTheWeek:(NSUInteger)weekDay forWeekOfTheMonth:(NSInteger)monthWeek end:(CalRecurrenceEnd *)end API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (id)initYearlyRecurrenceWithInterval:(NSUInteger)interval end:(CalRecurrenceEnd *)end API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (id)initYearlyRecurrenceWithInterval:(NSUInteger)interval forMonthsOfTheYear:(NSArray *)months end:(CalRecurrenceEnd *)end API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
- (id)initYearlyRecurrenceWithInterval:(NSUInteger)interval forDayOfTheWeek:(NSUInteger)weekDay forWeekOfTheMonth:(NSInteger)monthWeek forMonthsOfTheYear:(NSArray *)months end:(CalRecurrenceEnd *)end API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) CalRecurrenceEnd *recurrenceEnd API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) CalRecurrenceType recurrenceType API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSUInteger recurrenceInterval API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSUInteger firstDayOfTheWeek API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSArray *daysOfTheWeek API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSArray *daysOfTheMonth API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSArray *nthWeekDaysOfTheMonth API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@property (readonly) NSArray *monthsOfTheYear API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
@end

#ifdef __cplusplus
}
#endif
