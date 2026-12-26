/* Dates and times as text, in a locale's way or by a pattern (Unicode
 * Technical Standard 35, part 4). See NSDateFormatter in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_DATEFORMATTER_H
#define _SYSROOT_NS_DATEFORMATTER_H

#include <CoreFoundation/CFBase.h>
#include <Foundation/NSFormatter.h>

@class NSArray<ObjectType>, NSCalendar, NSDate, NSError, NSLocale, NSString, NSTimeZone;

NS_ASSUME_NONNULL_BEGIN

/* How much is written. The values are CFDateFormatterStyle's. */
typedef NS_ENUM(NSUInteger, NSDateFormatterStyle) {
    NSDateFormatterNoStyle NS_SWIFT_NAME(none) = 0,
    NSDateFormatterShortStyle NS_SWIFT_NAME(short) = 1,
    NSDateFormatterMediumStyle NS_SWIFT_NAME(medium) = 2,
    NSDateFormatterLongStyle NS_SWIFT_NAME(long) = 3,
    NSDateFormatterFullStyle NS_SWIFT_NAME(full) = 4
} NS_SWIFT_NAME(DateFormatter.Style);

typedef NS_ENUM(NSUInteger, NSDateFormatterBehavior) {
    NSDateFormatterBehaviorDefault NS_SWIFT_NAME(default) = 0,
    NSDateFormatterBehavior10_0 = 1000,
    NSDateFormatterBehavior10_4 = 1040
} NS_SWIFT_NAME(DateFormatter.Behavior);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(DateFormatter)
@interface NSDateFormatter : NSFormatter

- (NSString *)stringFromDate:(NSDate *)date;
- (nullable NSDate *)dateFromString:(NSString *)string;
- (BOOL)getObjectValue:(out id _Nullable *_Nullable)object
             forString:(NSString *)string
                 range:(inout nullable NSRange *)range
                 error:(out NSError **)error;
+ (NSString *)localizedStringFromDate:(NSDate *)date
                            dateStyle:(NSDateFormatterStyle)dateStyle
                            timeStyle:(NSDateFormatterStyle)timeStyle NS_SWIFT_NAME(localizedString(from:dateStyle:timeStyle:));
/* The locale's pattern with the fields of a template: "yMMMd". */
+ (nullable NSString *)dateFormatFromTemplate:(NSString *)fields
                                      options:(NSUInteger)options
                                       locale:(nullable NSLocale *)locale;
- (void)setLocalizedDateFormatFromTemplate:(NSString *)fields;

/* The way: styles, or a pattern. */
@property NSDateFormatterStyle dateStyle;
@property NSDateFormatterStyle timeStyle;
@property (null_resettable, copy) NSString *dateFormat;
@property NSFormattingContext formattingContext;
@property BOOL doesRelativeDateFormatting;
@property NSDateFormatterBehavior formatterBehavior;
@property (class) NSDateFormatterBehavior defaultFormatterBehavior;

/* The place. */
@property (null_resettable, copy) NSLocale *locale;
@property (null_resettable, copy) NSCalendar *calendar;
@property (null_resettable, copy) NSTimeZone *timeZone;

/* Reading. */
@property (getter=isLenient) BOOL lenient;
@property (nullable, copy) NSDate *defaultDate;
@property (nullable, copy) NSDate *twoDigitStartDate;
@property BOOL generatesCalendarDates;

/* The words, which are the locale's until others are set. "Standalone"
 * ones are for a month or a day with no date around it. */
@property (null_resettable, copy) NSString *AMSymbol;
@property (null_resettable, copy) NSString *PMSymbol;
@property (null_resettable, copy) NSArray<NSString *> *eraSymbols;
@property (null_resettable, copy) NSArray<NSString *> *longEraSymbols;
@property (null_resettable, copy) NSArray<NSString *> *monthSymbols;
@property (null_resettable, copy) NSArray<NSString *> *shortMonthSymbols;
@property (null_resettable, copy) NSArray<NSString *> *veryShortMonthSymbols;
@property (null_resettable, copy) NSArray<NSString *> *standaloneMonthSymbols;
@property (null_resettable, copy) NSArray<NSString *> *shortStandaloneMonthSymbols;
@property (null_resettable, copy) NSArray<NSString *> *veryShortStandaloneMonthSymbols;
@property (null_resettable, copy) NSArray<NSString *> *weekdaySymbols;
@property (null_resettable, copy) NSArray<NSString *> *shortWeekdaySymbols;
@property (null_resettable, copy) NSArray<NSString *> *veryShortWeekdaySymbols;
@property (null_resettable, copy) NSArray<NSString *> *standaloneWeekdaySymbols;
@property (null_resettable, copy) NSArray<NSString *> *shortStandaloneWeekdaySymbols;
@property (null_resettable, copy) NSArray<NSString *> *veryShortStandaloneWeekdaySymbols;
@property (null_resettable, copy) NSArray<NSString *> *quarterSymbols;
@property (null_resettable, copy) NSArray<NSString *> *shortQuarterSymbols;
@property (null_resettable, copy) NSArray<NSString *> *standaloneQuarterSymbols;
@property (null_resettable, copy) NSArray<NSString *> *shortStandaloneQuarterSymbols;

@end

NS_ASSUME_NONNULL_END

#endif
