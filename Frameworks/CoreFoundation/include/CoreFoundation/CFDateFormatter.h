#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFDATEFORMATTER__ 1

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDate.h>
#include <CoreFoundation/CFLocale.h>

typedef CFStringRef CFDateFormatterKey __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge_mutable(id))) __CFDateFormatter;
typedef struct __CFDateFormatter *CFDateFormatterRef;
extern CFStringRef CFDateFormatterCreateDateFormatFromTemplate(CFAllocatorRef allocator, CFStringRef tmplate, CFOptionFlags options, CFLocaleRef locale) API_AVAILABLE(macos(10.6), ios(4.0), watchos(2.0), tvos(9.0));
extern CFTypeID CFDateFormatterGetTypeID(void);
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFDateFormatterStyle : CFIndex;
typedef enum CFDateFormatterStyle CFDateFormatterStyle;

enum CFDateFormatterStyle : CFIndex {
    kCFDateFormatterNoStyle = 0,
    kCFDateFormatterShortStyle = 1,
    kCFDateFormatterMediumStyle = 2,
    kCFDateFormatterLongStyle = 3,
    kCFDateFormatterFullStyle = 4
};
#else
typedef CFIndex CFDateFormatterStyle;

enum {
    kCFDateFormatterNoStyle = 0,
    kCFDateFormatterShortStyle = 1,
    kCFDateFormatterMediumStyle = 2,
    kCFDateFormatterLongStyle = 3,
    kCFDateFormatterFullStyle = 4
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CFISO8601DateFormatOptions : CFOptionFlags;
typedef enum CFISO8601DateFormatOptions CFISO8601DateFormatOptions;

enum CFISO8601DateFormatOptions : CFOptionFlags {
    kCFISO8601DateFormatWithYear API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 0),
    kCFISO8601DateFormatWithMonth API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 1),
    kCFISO8601DateFormatWithWeekOfYear API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 2),
    kCFISO8601DateFormatWithDay API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 4),
    kCFISO8601DateFormatWithTime API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 5),
    kCFISO8601DateFormatWithTimeZone API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 6),
    kCFISO8601DateFormatWithSpaceBetweenDateAndTime API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 7),
    kCFISO8601DateFormatWithDashSeparatorInDate API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 8),
    kCFISO8601DateFormatWithColonSeparatorInTime API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 9),
    kCFISO8601DateFormatWithColonSeparatorInTimeZone API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 10),
    kCFISO8601DateFormatWithFractionalSeconds API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = (1UL << 11),
    kCFISO8601DateFormatWithFullDate API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = kCFISO8601DateFormatWithYear | kCFISO8601DateFormatWithMonth | kCFISO8601DateFormatWithDay | kCFISO8601DateFormatWithDashSeparatorInDate,
    kCFISO8601DateFormatWithFullTime API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = kCFISO8601DateFormatWithTime | kCFISO8601DateFormatWithColonSeparatorInTime | kCFISO8601DateFormatWithTimeZone | kCFISO8601DateFormatWithColonSeparatorInTimeZone,
    kCFISO8601DateFormatWithInternetDateTime API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = kCFISO8601DateFormatWithFullDate | kCFISO8601DateFormatWithFullTime
};
#else
typedef CFOptionFlags CFISO8601DateFormatOptions;

enum {
    kCFISO8601DateFormatWithYear API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 0),
    kCFISO8601DateFormatWithMonth API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 1),
    kCFISO8601DateFormatWithWeekOfYear API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 2),
    kCFISO8601DateFormatWithDay API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 4),
    kCFISO8601DateFormatWithTime API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 5),
    kCFISO8601DateFormatWithTimeZone API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 6),
    kCFISO8601DateFormatWithSpaceBetweenDateAndTime API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 7),
    kCFISO8601DateFormatWithDashSeparatorInDate API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 8),
    kCFISO8601DateFormatWithColonSeparatorInTime API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 9),
    kCFISO8601DateFormatWithColonSeparatorInTimeZone API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = (1UL << 10),
    kCFISO8601DateFormatWithFractionalSeconds API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) = (1UL << 11),
    kCFISO8601DateFormatWithFullDate API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = kCFISO8601DateFormatWithYear | kCFISO8601DateFormatWithMonth | kCFISO8601DateFormatWithDay | kCFISO8601DateFormatWithDashSeparatorInDate,
    kCFISO8601DateFormatWithFullTime API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = kCFISO8601DateFormatWithTime | kCFISO8601DateFormatWithColonSeparatorInTime | kCFISO8601DateFormatWithTimeZone | kCFISO8601DateFormatWithColonSeparatorInTimeZone,
    kCFISO8601DateFormatWithInternetDateTime API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0)) = kCFISO8601DateFormatWithFullDate | kCFISO8601DateFormatWithFullTime
};
#endif
extern CFDateFormatterRef CFDateFormatterCreateISO8601Formatter(CFAllocatorRef allocator, CFISO8601DateFormatOptions formatOptions) API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));
extern CFDateFormatterRef CFDateFormatterCreate(CFAllocatorRef allocator, CFLocaleRef locale, CFDateFormatterStyle dateStyle, CFDateFormatterStyle timeStyle);
extern CFLocaleRef CFDateFormatterGetLocale(CFDateFormatterRef formatter);
extern CFDateFormatterStyle CFDateFormatterGetDateStyle(CFDateFormatterRef formatter);
extern CFDateFormatterStyle CFDateFormatterGetTimeStyle(CFDateFormatterRef formatter);
extern CFStringRef CFDateFormatterGetFormat(CFDateFormatterRef formatter);
extern void CFDateFormatterSetFormat(CFDateFormatterRef formatter, CFStringRef formatString);
extern CFStringRef CFDateFormatterCreateStringWithDate(CFAllocatorRef allocator, CFDateFormatterRef formatter, CFDateRef date);
extern CFStringRef CFDateFormatterCreateStringWithAbsoluteTime(CFAllocatorRef allocator, CFDateFormatterRef formatter, CFAbsoluteTime at);
extern CFDateRef CFDateFormatterCreateDateFromString(CFAllocatorRef allocator, CFDateFormatterRef formatter, CFStringRef string, CFRange *rangep);
extern Boolean CFDateFormatterGetAbsoluteTimeFromString(CFDateFormatterRef formatter, CFStringRef string, CFRange *rangep, CFAbsoluteTime *atp);
extern void CFDateFormatterSetProperty(CFDateFormatterRef formatter, CFStringRef key, CFTypeRef value);
extern CFTypeRef CFDateFormatterCopyProperty(CFDateFormatterRef formatter, CFDateFormatterKey key);
extern const CFDateFormatterKey kCFDateFormatterIsLenient;
extern const CFDateFormatterKey kCFDateFormatterTimeZone;
extern const CFDateFormatterKey kCFDateFormatterCalendarName;
extern const CFDateFormatterKey kCFDateFormatterDefaultFormat;
extern const CFDateFormatterKey kCFDateFormatterTwoDigitStartDate;
extern const CFDateFormatterKey kCFDateFormatterDefaultDate;
extern const CFDateFormatterKey kCFDateFormatterCalendar;
extern const CFDateFormatterKey kCFDateFormatterEraSymbols;
extern const CFDateFormatterKey kCFDateFormatterMonthSymbols;
extern const CFDateFormatterKey kCFDateFormatterShortMonthSymbols;
extern const CFDateFormatterKey kCFDateFormatterWeekdaySymbols;
extern const CFDateFormatterKey kCFDateFormatterShortWeekdaySymbols;
extern const CFDateFormatterKey kCFDateFormatterAMSymbol;
extern const CFDateFormatterKey kCFDateFormatterPMSymbol;
extern const CFDateFormatterKey kCFDateFormatterLongEraSymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterVeryShortMonthSymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterStandaloneMonthSymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterShortStandaloneMonthSymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterVeryShortStandaloneMonthSymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterVeryShortWeekdaySymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterStandaloneWeekdaySymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterShortStandaloneWeekdaySymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterVeryShortStandaloneWeekdaySymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterQuarterSymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterShortQuarterSymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterStandaloneQuarterSymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterShortStandaloneQuarterSymbols API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterGregorianStartDate API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFDateFormatterKey kCFDateFormatterDoesRelativeDateFormattingKey API_AVAILABLE(macos(10.6), ios(4.0), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif
