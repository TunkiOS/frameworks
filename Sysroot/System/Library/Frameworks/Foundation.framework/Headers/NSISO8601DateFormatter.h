/* Dates as ISO 8601 and RFC 3339 write them, whatever the locale. See
 * NSISO8601DateFormatter in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_ISO8601DATEFORMATTER_H
#define _SYSROOT_NS_ISO8601DATEFORMATTER_H

#include <Foundation/NSFormatter.h>

@class NSDate, NSString, NSTimeZone;

NS_ASSUME_NONNULL_BEGIN

/* The parts that are written, and what stands between them. The numbers are
 * those of Core Foundation's option of the same name. */
typedef NS_OPTIONS(NSUInteger, NSISO8601DateFormatOptions) {
    NSISO8601DateFormatWithYear = 1UL << 0,
    NSISO8601DateFormatWithMonth = 1UL << 1,
    NSISO8601DateFormatWithWeekOfYear = 1UL << 2,
    NSISO8601DateFormatWithDay = 1UL << 4,
    NSISO8601DateFormatWithTime = 1UL << 5,
    NSISO8601DateFormatWithTimeZone = 1UL << 6,
    /* A space, where the standard has T. */
    NSISO8601DateFormatWithSpaceBetweenDateAndTime = 1UL << 7,
    NSISO8601DateFormatWithDashSeparatorInDate = 1UL << 8,
    NSISO8601DateFormatWithColonSeparatorInTime = 1UL << 9,
    NSISO8601DateFormatWithColonSeparatorInTimeZone = 1UL << 10,
    NSISO8601DateFormatWithFractionalSeconds = 1UL << 11,
    /* 2001-01-31, 04:05:06Z, and both. */
    NSISO8601DateFormatWithFullDate = 0x113,
    NSISO8601DateFormatWithFullTime = 0x660,
    NSISO8601DateFormatWithInternetDateTime = 0x773
} NS_SWIFT_NAME(ISO8601DateFormatter.Options);

FOUNDATION_EXPORT NS_SWIFT_NAME(ISO8601DateFormatter)
@interface NSISO8601DateFormatter : NSFormatter <NSSecureCoding>

/* The date and time of the internet, in GMT, unless they are set. */
- (instancetype)init NS_DESIGNATED_INITIALIZER;
@property NSISO8601DateFormatOptions formatOptions;
@property (null_resettable, copy) NSTimeZone *timeZone;

- (NSString *)stringFromDate:(NSDate *)date;
- (nullable NSDate *)dateFromString:(NSString *)string;
+ (NSString *)stringFromDate:(NSDate *)date timeZone:(NSTimeZone *)zone formatOptions:(NSISO8601DateFormatOptions)options;

@end

NS_ASSUME_NONNULL_END

#endif
