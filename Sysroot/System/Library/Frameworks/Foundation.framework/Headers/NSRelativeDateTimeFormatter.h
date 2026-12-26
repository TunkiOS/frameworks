/* A date by how far it is from another: "yesterday", "in two weeks". See
 * NSRelativeDateTimeFormatter in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_RELATIVEDATETIMEFORMATTER_H
#define _SYSROOT_NS_RELATIVEDATETIMEFORMATTER_H

#include <Foundation/NSDate.h>
#include <Foundation/NSFormatter.h>

@class NSCalendar, NSDateComponents, NSLocale, NSString;

NS_ASSUME_NONNULL_BEGIN

/* "1 day ago", or a word where the language has one. */
typedef NS_ENUM(NSInteger, NSRelativeDateTimeFormatterStyle) {
    NSRelativeDateTimeFormatterStyleNumeric = 0,
    NSRelativeDateTimeFormatterStyleNamed = 1
} NS_SWIFT_NAME(RelativeDateTimeFormatter.DateTimeStyle);

typedef NS_ENUM(NSInteger, NSRelativeDateTimeFormatterUnitsStyle) {
    NSRelativeDateTimeFormatterUnitsStyleFull = 0,
    NSRelativeDateTimeFormatterUnitsStyleSpellOut = 1,
    NSRelativeDateTimeFormatterUnitsStyleShort = 2,
    NSRelativeDateTimeFormatterUnitsStyleAbbreviated = 3
} NS_SWIFT_NAME(RelativeDateTimeFormatter.UnitsStyle);

FOUNDATION_EXPORT NS_SWIFT_NAME(RelativeDateTimeFormatter)
@interface NSRelativeDateTimeFormatter : NSFormatter

@property NSRelativeDateTimeFormatterStyle dateTimeStyle;
@property NSRelativeDateTimeFormatterUnitsStyle unitsStyle;
@property NSFormattingContext formattingContext;
@property (null_resettable, copy) NSCalendar *calendar;
@property (null_resettable, copy) NSLocale *locale;

- (NSString *)localizedStringForDate:(NSDate *)date relativeToDate:(NSDate *)reference;
- (NSString *)localizedStringFromDateComponents:(NSDateComponents *)components;
- (NSString *)localizedStringFromTimeInterval:(NSTimeInterval)seconds;
- (nullable NSString *)stringForObjectValue:(nullable id)object;

@end

NS_ASSUME_NONNULL_END

#endif
