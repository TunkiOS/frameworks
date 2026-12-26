/* Calendars: the units people divide time into, and arithmetic with them.
 * See "CFCalendar" in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_CALENDAR_H
#define _SYSROOT_CF_CALENDAR_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDate.h>
#include <CoreFoundation/CFLocale.h>
#include <CoreFoundation/CFTimeZone.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(NSCalendar) __CFCalendar;
typedef struct __CFCalendar *CFCalendarRef;

CF_EXPORT CFTypeID CFCalendarGetTypeID(void);
CF_EXPORT CFCalendarRef CFCalendarCopyCurrent(void);
CF_EXPORT CFCalendarRef CFCalendarCreateWithIdentifier(CFAllocatorRef allocator, CFCalendarIdentifier identifier);
CF_EXPORT CFCalendarIdentifier CFCalendarGetIdentifier(CFCalendarRef calendar);

/* Its conventions. */
CF_EXPORT CFLocaleRef CFCalendarCopyLocale(CFCalendarRef calendar);
CF_EXPORT void CFCalendarSetLocale(CFCalendarRef calendar, CFLocaleRef locale);
CF_EXPORT CFTimeZoneRef CFCalendarCopyTimeZone(CFCalendarRef calendar);
CF_EXPORT void CFCalendarSetTimeZone(CFCalendarRef calendar, CFTimeZoneRef zone);
CF_EXPORT CFIndex CFCalendarGetFirstWeekday(CFCalendarRef calendar);
CF_EXPORT void CFCalendarSetFirstWeekday(CFCalendarRef calendar, CFIndex weekday);
CF_EXPORT CFIndex CFCalendarGetMinimumDaysInFirstWeek(CFCalendarRef calendar);
CF_EXPORT void CFCalendarSetMinimumDaysInFirstWeek(CFCalendarRef calendar, CFIndex days);

/* Units, one bit each. */
typedef CF_OPTIONS(CFOptionFlags, CFCalendarUnit) {
    kCFCalendarUnitEra = 1UL << 1,
    kCFCalendarUnitYear = 1UL << 2,
    kCFCalendarUnitMonth = 1UL << 3,
    kCFCalendarUnitDay = 1UL << 4,
    kCFCalendarUnitHour = 1UL << 5,
    kCFCalendarUnitMinute = 1UL << 6,
    kCFCalendarUnitSecond = 1UL << 7,
    kCFCalendarUnitWeek = 1UL << 8,
    kCFCalendarUnitWeekday = 1UL << 9,
    kCFCalendarUnitWeekdayOrdinal = 1UL << 10,
    kCFCalendarUnitQuarter = 1UL << 11,
    kCFCalendarUnitWeekOfMonth = 1UL << 12,
    kCFCalendarUnitWeekOfYear = 1UL << 13,
    kCFCalendarUnitYearForWeekOfYear = 1UL << 14,
    kCFCalendarUnitDayOfYear = 1UL << 16
};

/* How many of one unit another has, and which one a time is in. */
CF_EXPORT CFRange CFCalendarGetMinimumRangeOfUnit(CFCalendarRef calendar, CFCalendarUnit unit);
CF_EXPORT CFRange CFCalendarGetMaximumRangeOfUnit(CFCalendarRef calendar, CFCalendarUnit unit);
CF_EXPORT CFRange CFCalendarGetRangeOfUnit(CFCalendarRef calendar, CFCalendarUnit smaller, CFCalendarUnit larger,
                                           CFAbsoluteTime time);
CF_EXPORT CFIndex CFCalendarGetOrdinalityOfUnit(CFCalendarRef calendar, CFCalendarUnit smaller,
                                                CFCalendarUnit larger, CFAbsoluteTime time);
CF_EXPORT Boolean CFCalendarGetTimeRangeOfUnit(CFCalendarRef calendar, CFCalendarUnit unit, CFAbsoluteTime time,
                                               CFAbsoluteTime *start, CFTimeInterval *length);

/* Times from components and back. The description has a letter for each
 * argument that follows, as in "yMdHms". */
CF_ENUM(CFOptionFlags) {
    kCFCalendarComponentsWrap = 1UL
};
CF_EXPORT Boolean CFCalendarComposeAbsoluteTime(CFCalendarRef calendar, CFAbsoluteTime *time,
                                                const char *description, ...);
CF_EXPORT Boolean CFCalendarDecomposeAbsoluteTime(CFCalendarRef calendar, CFAbsoluteTime time,
                                                  const char *description, ...);
CF_EXPORT Boolean CFCalendarAddComponents(CFCalendarRef calendar, CFAbsoluteTime *time, CFOptionFlags options,
                                          const char *description, ...);
CF_EXPORT Boolean CFCalendarGetComponentDifference(CFCalendarRef calendar, CFAbsoluteTime start, CFAbsoluteTime end,
                                                   CFOptionFlags options, const char *description, ...);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
