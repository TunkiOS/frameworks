/* Calendars, which divide time into years, months and days, and those
 * divisions of a date. See NSCalendar and NSDateComponents in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_CALENDAR_H
#define _SYSROOT_NS_CALENDAR_H

#include <CoreFoundation/CFCalendar.h>
#include <Foundation/NSDate.h>
#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSRange.h>

@class NSArray<ObjectType>, NSDateComponents, NSLocale, NSString, NSTimeZone;

NS_ASSUME_NONNULL_BEGIN

typedef NSString *NSCalendarIdentifier NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSCalendar.Identifier);
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierGregorian;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierISO8601;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierBuddhist;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierChinese;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierCoptic;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierEthiopicAmeteAlem;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierEthiopicAmeteMihret;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierHebrew;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierIndian;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierIslamic;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierIslamicCivil;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierIslamicTabular;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierIslamicUmmAlQura;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierJapanese;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierPersian;
FOUNDATION_EXPORT const NSCalendarIdentifier NSCalendarIdentifierRepublicOfChina;

typedef NS_OPTIONS(NSUInteger, NSCalendarUnit) {
    NSCalendarUnitEra = kCFCalendarUnitEra,
    NSCalendarUnitYear = kCFCalendarUnitYear,
    NSCalendarUnitMonth = kCFCalendarUnitMonth,
    NSCalendarUnitDay = kCFCalendarUnitDay,
    NSCalendarUnitHour = kCFCalendarUnitHour,
    NSCalendarUnitMinute = kCFCalendarUnitMinute,
    NSCalendarUnitSecond = kCFCalendarUnitSecond,
    NSCalendarUnitNanosecond = 1UL << 15,
    /* Days by week, and weeks by month and year. */
    NSCalendarUnitWeekday = kCFCalendarUnitWeekday,
    NSCalendarUnitWeekdayOrdinal = kCFCalendarUnitWeekdayOrdinal,
    NSCalendarUnitQuarter = kCFCalendarUnitQuarter,
    NSCalendarUnitWeekOfMonth = kCFCalendarUnitWeekOfMonth,
    NSCalendarUnitWeekOfYear = kCFCalendarUnitWeekOfYear,
    NSCalendarUnitYearForWeekOfYear = kCFCalendarUnitYearForWeekOfYear,
    NSCalendarUnitDayOfYear = 1UL << 16,
    /* What the date components hold besides numbers. */
    NSCalendarUnitCalendar = 1UL << 20,
    NSCalendarUnitTimeZone = 1UL << 21
} NS_SWIFT_NAME(NSCalendar.Unit);

/* How dates are added to, compared and searched for. */
typedef NS_OPTIONS(NSUInteger, NSCalendarOptions) {
    NSCalendarWrapComponents = 1UL << 0,
    NSCalendarMatchStrictly = 1UL << 1,
    NSCalendarSearchBackwards = 1UL << 2,
    /* For a time that does not exist on a day. */
    NSCalendarMatchPreviousTimePreservingSmallerUnits = 1UL << 8,
    NSCalendarMatchNextTimePreservingSmallerUnits = 1UL << 9,
    NSCalendarMatchNextTime = 1UL << 10,
    /* For one that comes twice. */
    NSCalendarMatchFirst = 1UL << 12,
    NSCalendarMatchLast = 1UL << 13
} NS_SWIFT_NAME(NSCalendar.Options);

FOUNDATION_EXPORT _SYSROOT_SWIFT_BRIDGED("Calendar")
@interface NSCalendar : NSObject <NSCopying, NSSecureCoding>

@property (class, readonly, copy) NSCalendar *currentCalendar;
@property (class, readonly, strong) NSCalendar *autoupdatingCurrentCalendar;
+ (nullable NSCalendar *)calendarWithIdentifier:(NSCalendarIdentifier)identifier;
- (instancetype)init NS_UNAVAILABLE;
- (nullable id)initWithCalendarIdentifier:(NSCalendarIdentifier)identifier NS_DESIGNATED_INITIALIZER;

@property (readonly, copy) NSCalendarIdentifier calendarIdentifier;
@property (nullable, copy) NSLocale *locale;
@property (copy) NSTimeZone *timeZone;
@property NSUInteger firstWeekday;
@property NSUInteger minimumDaysInFirstWeek;

/* Names, in the calendar's locale: in full, short or a letter, and as they
 * stand by themselves. */
@property (readonly, copy) NSArray<NSString *> *eraSymbols;
@property (readonly, copy) NSArray<NSString *> *longEraSymbols;
@property (readonly, copy) NSArray<NSString *> *monthSymbols;
@property (readonly, copy) NSArray<NSString *> *shortMonthSymbols;
@property (readonly, copy) NSArray<NSString *> *veryShortMonthSymbols;
@property (readonly, copy) NSArray<NSString *> *standaloneMonthSymbols;
@property (readonly, copy) NSArray<NSString *> *shortStandaloneMonthSymbols;
@property (readonly, copy) NSArray<NSString *> *veryShortStandaloneMonthSymbols;
@property (readonly, copy) NSArray<NSString *> *weekdaySymbols;
@property (readonly, copy) NSArray<NSString *> *shortWeekdaySymbols;
@property (readonly, copy) NSArray<NSString *> *veryShortWeekdaySymbols;
@property (readonly, copy) NSArray<NSString *> *standaloneWeekdaySymbols;
@property (readonly, copy) NSArray<NSString *> *shortStandaloneWeekdaySymbols;
@property (readonly, copy) NSArray<NSString *> *veryShortStandaloneWeekdaySymbols;
@property (readonly, copy) NSArray<NSString *> *quarterSymbols;
@property (readonly, copy) NSArray<NSString *> *shortQuarterSymbols;
@property (readonly, copy) NSArray<NSString *> *standaloneQuarterSymbols;
@property (readonly, copy) NSArray<NSString *> *shortStandaloneQuarterSymbols;
@property (readonly, copy) NSString *AMSymbol;
@property (readonly, copy) NSString *PMSymbol;

/* How many of a unit there are, always and in one of a larger unit. */
- (NSRange)minimumRangeOfUnit:(NSCalendarUnit)unit;
- (NSRange)maximumRangeOfUnit:(NSCalendarUnit)unit;
- (NSRange)rangeOfUnit:(NSCalendarUnit)smaller inUnit:(NSCalendarUnit)larger forDate:(NSDate *)date;
- (NSUInteger)ordinalityOfUnit:(NSCalendarUnit)smaller inUnit:(NSCalendarUnit)larger forDate:(NSDate *)date;
- (BOOL)rangeOfUnit:(NSCalendarUnit)unit
          startDate:(NSDate *_Nullable *_Nullable)start
           interval:(nullable NSTimeInterval *)length
            forDate:(NSDate *)date;

/* A date's components, and a date of components. */
- (NSDateComponents *)components:(NSCalendarUnit)units fromDate:(NSDate *)date;
- (NSDateComponents *)componentsInTimeZone:(NSTimeZone *)zone fromDate:(NSDate *)date;
- (NSInteger)component:(NSCalendarUnit)unit fromDate:(NSDate *)date;
- (void)getEra:(out nullable NSInteger *)era
          year:(out nullable NSInteger *)year
         month:(out nullable NSInteger *)month
           day:(out nullable NSInteger *)day
      fromDate:(NSDate *)date;
- (void)getEra:(out nullable NSInteger *)era
    yearForWeekOfYear:(out nullable NSInteger *)year
           weekOfYear:(out nullable NSInteger *)week
              weekday:(out nullable NSInteger *)weekday
             fromDate:(NSDate *)date;
- (void)getHour:(out nullable NSInteger *)hour
         minute:(out nullable NSInteger *)minute
         second:(out nullable NSInteger *)second
     nanosecond:(out nullable NSInteger *)nanosecond
       fromDate:(NSDate *)date;
- (nullable NSDate *)dateFromComponents:(NSDateComponents *)components;
- (nullable NSDate *)dateWithEra:(NSInteger)era
                            year:(NSInteger)year
                           month:(NSInteger)month
                             day:(NSInteger)day
                            hour:(NSInteger)hour
                          minute:(NSInteger)minute
                          second:(NSInteger)second
                      nanosecond:(NSInteger)nanosecond
    NS_SWIFT_NAME(date(era:year:month:day:hour:minute:second:nanosecond:));
- (nullable NSDate *)dateWithEra:(NSInteger)era
               yearForWeekOfYear:(NSInteger)year
                      weekOfYear:(NSInteger)week
                         weekday:(NSInteger)weekday
                            hour:(NSInteger)hour
                          minute:(NSInteger)minute
                          second:(NSInteger)second
                      nanosecond:(NSInteger)nanosecond
    NS_SWIFT_NAME(date(era:yearForWeekOfYear:weekOfYear:weekday:hour:minute:second:nanosecond:));
- (NSDate *)startOfDayForDate:(NSDate *)date;

/* Adding, and the difference of two dates. */
- (nullable NSDate *)dateByAddingComponents:(NSDateComponents *)components
                                     toDate:(NSDate *)date
                                    options:(NSCalendarOptions)options;
- (nullable NSDate *)dateByAddingUnit:(NSCalendarUnit)unit
                                value:(NSInteger)value
                               toDate:(NSDate *)date
                              options:(NSCalendarOptions)options;
- (NSDateComponents *)components:(NSCalendarUnit)units
                        fromDate:(NSDate *)start
                          toDate:(NSDate *)end
                         options:(NSCalendarOptions)options;
- (NSDateComponents *)components:(NSCalendarUnit)units
              fromDateComponents:(NSDateComponents *)start
                toDateComponents:(NSDateComponents *)end
                         options:(NSCalendarOptions)options;

/* Comparing, as finely as a unit. */
- (NSComparisonResult)compareDate:(NSDate *)left toDate:(NSDate *)right toUnitGranularity:(NSCalendarUnit)unit;
- (BOOL)isDate:(NSDate *)left equalToDate:(NSDate *)right toUnitGranularity:(NSCalendarUnit)unit;
- (BOOL)isDate:(NSDate *)left inSameDayAsDate:(NSDate *)right;
- (BOOL)isDateInToday:(NSDate *)date NS_SWIFT_NAME(isDateInToday(_:));
- (BOOL)isDateInYesterday:(NSDate *)date NS_SWIFT_NAME(isDateInYesterday(_:));
- (BOOL)isDateInTomorrow:(NSDate *)date NS_SWIFT_NAME(isDateInTomorrow(_:));
- (BOOL)isDateInWeekend:(NSDate *)date NS_SWIFT_NAME(isDateInWeekend(_:));
- (BOOL)rangeOfWeekendStartDate:(out NSDate *_Nullable *_Nullable)start
                       interval:(out nullable NSTimeInterval *)length
                 containingDate:(NSDate *)date;
- (BOOL)nextWeekendStartDate:(out NSDate *_Nullable *_Nullable)start
                    interval:(out nullable NSTimeInterval *)length
                     options:(NSCalendarOptions)options
                   afterDate:(NSDate *)date;

/* Searching for a date with some components. */
- (void)enumerateDatesStartingAfterDate:(NSDate *)start
                     matchingComponents:(NSDateComponents *)components
                                options:(NSCalendarOptions)options
                             usingBlock:(void(NS_NOESCAPE ^)(NSDate *_Nullable date, BOOL exactMatch, BOOL *stop))block
    NS_SWIFT_NAME(enumerateDates(startingAfter:matching:options:using:));
- (nullable NSDate *)nextDateAfterDate:(NSDate *)date
                    matchingComponents:(NSDateComponents *)components
                               options:(NSCalendarOptions)options;
- (nullable NSDate *)nextDateAfterDate:(NSDate *)date
                          matchingUnit:(NSCalendarUnit)unit
                                 value:(NSInteger)value
                               options:(NSCalendarOptions)options;
- (nullable NSDate *)nextDateAfterDate:(NSDate *)date
                          matchingHour:(NSInteger)hour
                                minute:(NSInteger)minute
                                second:(NSInteger)second
                               options:(NSCalendarOptions)options;
- (nullable NSDate *)dateBySettingUnit:(NSCalendarUnit)unit
                                 value:(NSInteger)value
                                ofDate:(NSDate *)date
                               options:(NSCalendarOptions)options;
- (nullable NSDate *)dateBySettingHour:(NSInteger)hour
                                minute:(NSInteger)minute
                                second:(NSInteger)second
                                ofDate:(NSDate *)date
                               options:(NSCalendarOptions)options;
- (BOOL)date:(NSDate *)date matchesComponents:(NSDateComponents *)components;

@end

/* A new day began. */
FOUNDATION_EXPORT const NSNotificationName NSCalendarDayChangedNotification;

/* The value of a component that was not set. */
NS_ENUM(NSInteger) {
    NSDateComponentUndefined = NSIntegerMax
};

FOUNDATION_EXPORT _SYSROOT_SWIFT_BRIDGED("DateComponents")
@interface NSDateComponents : NSObject <NSCopying, NSSecureCoding>

@property (nullable, copy) NSCalendar *calendar;
@property (nullable, copy) NSTimeZone *timeZone;

@property NSInteger era;
@property NSInteger year;
@property NSInteger month;
@property (getter=isLeapMonth) BOOL leapMonth;
@property (getter=isRepeatedDay) BOOL repeatedDay;
@property NSInteger day;
@property NSInteger hour;
@property NSInteger minute;
@property NSInteger second;
@property NSInteger nanosecond;
@property NSInteger weekday;
@property NSInteger weekdayOrdinal;
@property NSInteger quarter;
@property NSInteger weekOfMonth;
@property NSInteger weekOfYear;
@property NSInteger yearForWeekOfYear;
@property NSInteger dayOfYear;

- (void)setValue:(NSInteger)value forComponent:(NSCalendarUnit)unit;
- (NSInteger)valueForComponent:(NSCalendarUnit)unit;

/* The date they make in their calendar, and whether there is one. */
@property (nullable, readonly, copy) NSDate *date;
@property (getter=isValidDate, readonly) BOOL validDate;
- (BOOL)isValidDateInCalendar:(NSCalendar *)calendar;

@end

NS_ASSUME_NONNULL_END

#endif
