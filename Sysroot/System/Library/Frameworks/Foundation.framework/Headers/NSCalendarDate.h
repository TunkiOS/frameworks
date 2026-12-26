/* A date with a time zone and a format of its own. Deprecated: new code uses
 * NSDate with NSCalendar and NSDateFormatter. See NSCalendarDate in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_CALENDARDATE_H
#define _SYSROOT_NS_CALENDARDATE_H

#include <Foundation/NSDate.h>

@class NSString, NSTimeZone;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_UNAVAILABLE("Use Calendar and Date")
@interface NSCalendarDate : NSDate

/* Now, */
+ (id)calendarDate;
/* from its parts, */
+ (id)dateWithYear:(NSInteger)year
             month:(NSUInteger)month
               day:(NSUInteger)day
              hour:(NSUInteger)hour
            minute:(NSUInteger)minute
            second:(NSUInteger)second
          timeZone:(nullable NSTimeZone *)zone;
- (id)initWithYear:(NSInteger)year
             month:(NSUInteger)month
               day:(NSUInteger)day
              hour:(NSUInteger)hour
            minute:(NSUInteger)minute
            second:(NSUInteger)second
          timeZone:(nullable NSTimeZone *)zone;
/* or from a string, in a format like that of strftime(3). */
+ (nullable id)dateWithString:(NSString *)string calendarFormat:(NSString *)format;
+ (nullable id)dateWithString:(NSString *)string calendarFormat:(NSString *)format locale:(nullable id)locale;
- (nullable id)initWithString:(NSString *)string;
- (nullable id)initWithString:(NSString *)string calendarFormat:(NSString *)format;
- (nullable id)initWithString:(NSString *)string calendarFormat:(NSString *)format locale:(nullable id)locale;

- (NSTimeZone *)timeZone;
- (void)setTimeZone:(nullable NSTimeZone *)zone;
- (NSString *)calendarFormat;
- (void)setCalendarFormat:(nullable NSString *)format;

/* The parts. Days of the week begin at 0, a Sunday; the others at 1. */
- (NSInteger)yearOfCommonEra;
- (NSInteger)monthOfYear;
- (NSInteger)dayOfMonth;
- (NSInteger)dayOfWeek;
- (NSInteger)dayOfYear;
- (NSInteger)dayOfCommonEra;
- (NSInteger)hourOfDay;
- (NSInteger)minuteOfHour;
- (NSInteger)secondOfMinute;

/* A date so much later, and how much later this one is. */
- (NSCalendarDate *)dateByAddingYears:(NSInteger)years
                               months:(NSInteger)months
                                 days:(NSInteger)days
                                hours:(NSInteger)hours
                              minutes:(NSInteger)minutes
                              seconds:(NSInteger)seconds;
- (void)years:(nullable NSInteger *)years
       months:(nullable NSInteger *)months
         days:(nullable NSInteger *)days
        hours:(nullable NSInteger *)hours
      minutes:(nullable NSInteger *)minutes
      seconds:(nullable NSInteger *)seconds
    sinceDate:(NSCalendarDate *)date;

- (NSString *)descriptionWithCalendarFormat:(NSString *)format;
- (NSString *)descriptionWithCalendarFormat:(NSString *)format locale:(nullable id)locale;

@end

NS_ASSUME_NONNULL_END

#endif
