/* Two dates as text, with what they share written once. See
 * NSDateIntervalFormatter in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_DATEINTERVALFORMATTER_H
#define _SYSROOT_NS_DATEINTERVALFORMATTER_H

#include <Foundation/NSDateInterval.h>
#include <Foundation/NSFormatter.h>

@class NSCalendar, NSDate, NSLocale, NSString, NSTimeZone;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, NSDateIntervalFormatterStyle) {
    NSDateIntervalFormatterNoStyle NS_SWIFT_NAME(none) = 0,
    NSDateIntervalFormatterShortStyle NS_SWIFT_NAME(short) = 1,
    NSDateIntervalFormatterMediumStyle NS_SWIFT_NAME(medium) = 2,
    NSDateIntervalFormatterLongStyle NS_SWIFT_NAME(long) = 3,
    NSDateIntervalFormatterFullStyle NS_SWIFT_NAME(full) = 4
} NS_SWIFT_NAME(DateIntervalFormatter.Style);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(DateIntervalFormatter)
@interface NSDateIntervalFormatter : NSFormatter

@property (null_resettable, copy) NSLocale *locale;
@property (null_resettable, copy) NSCalendar *calendar;
@property (null_resettable, copy) NSTimeZone *timeZone;

/* The fields wanted, in the letters of UTS #35, or a style for each half. */
@property (null_resettable, copy) NSString *dateTemplate;
@property NSDateIntervalFormatterStyle dateStyle;
@property NSDateIntervalFormatterStyle timeStyle;

- (NSString *)stringFromDate:(NSDate *)from toDate:(NSDate *)to;
- (nullable NSString *)stringFromDateInterval:(NSDateInterval *)interval;

@end

NS_ASSUME_NONNULL_END

#endif
