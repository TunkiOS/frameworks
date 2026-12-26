/* Dates as text, and back, in a locale's way or ISO 8601's. See
 * "CFDateFormatter" in Apple's Core Foundation documentation; formats are
 * written as in Unicode Technical Standard 35. */
#ifndef _SYSROOT_CF_DATEFORMATTER_H
#define _SYSROOT_CF_DATEFORMATTER_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDate.h>
#include <CoreFoundation/CFLocale.h>
#include <CoreFoundation/CFString.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(id) __CFDateFormatter;
typedef struct __CFDateFormatter *CFDateFormatterRef;

/* The locale's formats, by length, one for the date and one for the time. */
typedef CF_ENUM(CFIndex, CFDateFormatterStyle) {
    kCFDateFormatterNoStyle = 0,
    kCFDateFormatterShortStyle = 1,
    kCFDateFormatterMediumStyle = 2,
    kCFDateFormatterLongStyle = 3,
    kCFDateFormatterFullStyle = 4
};

/* The parts of an ISO 8601 date, and what is between them. */
typedef CF_OPTIONS(CFOptionFlags, CFISO8601DateFormatOptions) {
    kCFISO8601DateFormatWithYear = 1UL << 0,
    kCFISO8601DateFormatWithMonth = 1UL << 1,
    kCFISO8601DateFormatWithWeekOfYear = 1UL << 2,
    kCFISO8601DateFormatWithDay = 1UL << 4,
    kCFISO8601DateFormatWithTime = 1UL << 5,
    kCFISO8601DateFormatWithTimeZone = 1UL << 6,
    kCFISO8601DateFormatWithSpaceBetweenDateAndTime = 1UL << 7,
    kCFISO8601DateFormatWithDashSeparatorInDate = 1UL << 8,
    kCFISO8601DateFormatWithColonSeparatorInTime = 1UL << 9,
    kCFISO8601DateFormatWithColonSeparatorInTimeZone = 1UL << 10,
    kCFISO8601DateFormatWithFractionalSeconds = 1UL << 11,
    /* 2001-02-03, 04:05:06Z, and both as RFC 3339 has them. */
    kCFISO8601DateFormatWithFullDate = kCFISO8601DateFormatWithYear | kCFISO8601DateFormatWithMonth
        | kCFISO8601DateFormatWithDay | kCFISO8601DateFormatWithDashSeparatorInDate,
    kCFISO8601DateFormatWithFullTime = kCFISO8601DateFormatWithTime | kCFISO8601DateFormatWithTimeZone
        | kCFISO8601DateFormatWithColonSeparatorInTime | kCFISO8601DateFormatWithColonSeparatorInTimeZone,
    kCFISO8601DateFormatWithInternetDateTime = kCFISO8601DateFormatWithFullDate | kCFISO8601DateFormatWithFullTime
};

/* A formatter, and what it was made with. Its format can be another. */
CF_EXPORT CFTypeID CFDateFormatterGetTypeID(void);
CF_EXPORT CFDateFormatterRef CFDateFormatterCreate(CFAllocatorRef allocator, CFLocaleRef locale,
                                                   CFDateFormatterStyle date, CFDateFormatterStyle time);
CF_EXPORT CFDateFormatterRef CFDateFormatterCreateISO8601Formatter(CFAllocatorRef allocator,
                                                                   CFISO8601DateFormatOptions options);
CF_EXPORT CFLocaleRef CFDateFormatterGetLocale(CFDateFormatterRef formatter);
CF_EXPORT CFDateFormatterStyle CFDateFormatterGetDateStyle(CFDateFormatterRef formatter);
CF_EXPORT CFDateFormatterStyle CFDateFormatterGetTimeStyle(CFDateFormatterRef formatter);
CF_EXPORT CFStringRef CFDateFormatterGetFormat(CFDateFormatterRef formatter);
CF_EXPORT void CFDateFormatterSetFormat(CFDateFormatterRef formatter, CFStringRef format);
/* The format with which a locale writes the given parts. */
CF_EXPORT CFStringRef CFDateFormatterCreateDateFormatFromTemplate(CFAllocatorRef allocator, CFStringRef parts,
                                                                  CFOptionFlags options, CFLocaleRef locale);

/* To text, and from it: the range says where to read, and then where the
 * date was. */
CF_EXPORT CFStringRef CFDateFormatterCreateStringWithDate(CFAllocatorRef allocator, CFDateFormatterRef formatter,
                                                          CFDateRef date);
CF_EXPORT CFStringRef CFDateFormatterCreateStringWithAbsoluteTime(CFAllocatorRef allocator,
                                                                  CFDateFormatterRef formatter,
                                                                  CFAbsoluteTime time);
CF_EXPORT CFDateRef CFDateFormatterCreateDateFromString(CFAllocatorRef allocator, CFDateFormatterRef formatter,
                                                        CFStringRef string, CFRange *range);
CF_EXPORT Boolean CFDateFormatterGetAbsoluteTimeFromString(CFDateFormatterRef formatter, CFStringRef string,
                                                           CFRange *range, CFAbsoluteTime *time);

/* Properties, by key. */
typedef CFStringRef CFDateFormatterKey CF_STRING_ENUM;
CF_EXPORT CFTypeRef CFDateFormatterCopyProperty(CFDateFormatterRef formatter, CFDateFormatterKey key);
CF_EXPORT void CFDateFormatterSetProperty(CFDateFormatterRef formatter, CFStringRef key, CFTypeRef value);
/* How dates are counted and read. */
CF_EXPORT const CFDateFormatterKey kCFDateFormatterCalendar;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterCalendarName;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterTimeZone;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterIsLenient;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterDefaultDate;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterTwoDigitStartDate;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterGregorianStartDate;
/* How they are written: the styles' own format, and "yesterday". */
CF_EXPORT const CFDateFormatterKey kCFDateFormatterDefaultFormat;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterDoesRelativeDateFormattingKey;
/* Names, as arrays. "Standalone" are those not within a date. */
CF_EXPORT const CFDateFormatterKey kCFDateFormatterEraSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterLongEraSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterQuarterSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterShortQuarterSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterStandaloneQuarterSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterShortStandaloneQuarterSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterMonthSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterShortMonthSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterVeryShortMonthSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterStandaloneMonthSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterShortStandaloneMonthSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterVeryShortStandaloneMonthSymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterWeekdaySymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterShortWeekdaySymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterVeryShortWeekdaySymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterStandaloneWeekdaySymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterShortStandaloneWeekdaySymbols;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterVeryShortStandaloneWeekdaySymbols;
/* These two are strings. */
CF_EXPORT const CFDateFormatterKey kCFDateFormatterAMSymbol;
CF_EXPORT const CFDateFormatterKey kCFDateFormatterPMSymbol;

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
