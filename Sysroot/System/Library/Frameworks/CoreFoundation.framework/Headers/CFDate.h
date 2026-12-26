/* Dates: seconds from the start of 2001 in Greenwich, and the older calls
 * that split them by the Gregorian calendar. See "CFDate" and "Time
 * Utilities" in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_DATE_H
#define _SYSROOT_CF_DATE_H

#include <CoreFoundation/CFBase.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

typedef double CFTimeInterval;
typedef CFTimeInterval CFAbsoluteTime;

CF_EXPORT CFAbsoluteTime CFAbsoluteTimeGetCurrent(void);
/* From 1970 and from 1904 to 2001. */
CF_EXPORT const CFTimeInterval kCFAbsoluteTimeIntervalSince1970;
CF_EXPORT const CFTimeInterval kCFAbsoluteTimeIntervalSince1904;

struct CF_BRIDGED_TYPE(NSDate) __CFDate;
typedef const struct __CFDate *CFDateRef;

CF_EXPORT CFTypeID CFDateGetTypeID(void);
CF_EXPORT CFDateRef CFDateCreate(CFAllocatorRef allocator, CFAbsoluteTime time);
CF_EXPORT CFAbsoluteTime CFDateGetAbsoluteTime(CFDateRef date);
CF_EXPORT CFTimeInterval CFDateGetTimeIntervalSinceDate(CFDateRef date, CFDateRef earlier);
CF_EXPORT CFComparisonResult CFDateCompare(CFDateRef left, CFDateRef right, void *context);

struct CF_BRIDGED_TYPE(NSTimeZone) __CFTimeZone;
typedef const struct __CFTimeZone *CFTimeZoneRef;

/* A date by the Gregorian calendar, and an amount of time in its units. */
typedef struct {
    SInt32 year;
    SInt8 month;
    SInt8 day;
    SInt8 hour;
    SInt8 minute;
    double second;
} CFGregorianDate;
typedef struct {
    SInt32 years;
    SInt32 months;
    SInt32 days;
    SInt32 hours;
    SInt32 minutes;
    double seconds;
} CFGregorianUnits;
typedef CF_OPTIONS(CFOptionFlags, CFGregorianUnitFlags) {
    kCFGregorianUnitsYears = 1UL,
    kCFGregorianUnitsMonths = 2UL,
    kCFGregorianUnitsDays = 4UL,
    kCFGregorianUnitsHours = 8UL,
    kCFGregorianUnitsMinutes = 16UL,
    kCFGregorianUnitsSeconds = 32UL,
    kCFGregorianAllUnits = 0xFFFFFF
};

CF_EXPORT Boolean CFGregorianDateIsValid(CFGregorianDate date, CFOptionFlags units);
CF_EXPORT CFAbsoluteTime CFGregorianDateGetAbsoluteTime(CFGregorianDate date, CFTimeZoneRef zone);
CF_EXPORT CFGregorianDate CFAbsoluteTimeGetGregorianDate(CFAbsoluteTime time, CFTimeZoneRef zone);
CF_EXPORT CFAbsoluteTime CFAbsoluteTimeAddGregorianUnits(CFAbsoluteTime time, CFTimeZoneRef zone,
                                                         CFGregorianUnits units);
CF_EXPORT CFGregorianUnits CFAbsoluteTimeGetDifferenceAsGregorianUnits(CFAbsoluteTime later, CFAbsoluteTime earlier,
                                                                       CFTimeZoneRef zone, CFOptionFlags units);
CF_EXPORT SInt32 CFAbsoluteTimeGetDayOfWeek(CFAbsoluteTime time, CFTimeZoneRef zone);
CF_EXPORT SInt32 CFAbsoluteTimeGetDayOfYear(CFAbsoluteTime time, CFTimeZoneRef zone);
CF_EXPORT SInt32 CFAbsoluteTimeGetWeekOfYear(CFAbsoluteTime time, CFTimeZoneRef zone);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
