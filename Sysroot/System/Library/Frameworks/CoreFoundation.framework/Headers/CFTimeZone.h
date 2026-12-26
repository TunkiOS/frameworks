/* Time zones, by name or by seconds from Greenwich. See "CFTimeZone" in
 * Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_TIMEZONE_H
#define _SYSROOT_CF_TIMEZONE_H

#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDate.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFLocale.h>
#include <CoreFoundation/CFNotificationCenter.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

CF_EXPORT CFTypeID CFTimeZoneGetTypeID(void);

/* The system's zone, and the program's, which is the same until set. */
CF_EXPORT CFTimeZoneRef CFTimeZoneCopySystem(void);
CF_EXPORT void CFTimeZoneResetSystem(void);
CF_EXPORT CFTimeZoneRef CFTimeZoneCopyDefault(void);
CF_EXPORT void CFTimeZoneSetDefault(CFTimeZoneRef zone);
CF_EXPORT const CFNotificationName kCFTimeZoneSystemTimeZoneDidChangeNotification;

/* The names of zones, and the abbreviations that stand for some of them. */
CF_EXPORT CFArrayRef CFTimeZoneCopyKnownNames(void);
CF_EXPORT CFDictionaryRef CFTimeZoneCopyAbbreviationDictionary(void);
CF_EXPORT void CFTimeZoneSetAbbreviationDictionary(CFDictionaryRef abbreviations);

/* Making zones; the data is a file's, as in tzfile(5). */
CF_EXPORT CFTimeZoneRef CFTimeZoneCreate(CFAllocatorRef allocator, CFStringRef name, CFDataRef data);
CF_EXPORT CFTimeZoneRef CFTimeZoneCreateWithTimeIntervalFromGMT(CFAllocatorRef allocator, CFTimeInterval interval);
CF_EXPORT CFTimeZoneRef CFTimeZoneCreateWithName(CFAllocatorRef allocator, CFStringRef name,
                                                 Boolean abbreviationsToo);

/* What a zone is called, and what it does at a given time. */
CF_EXPORT CFStringRef CFTimeZoneGetName(CFTimeZoneRef zone);
CF_EXPORT CFDataRef CFTimeZoneGetData(CFTimeZoneRef zone);
CF_EXPORT CFTimeInterval CFTimeZoneGetSecondsFromGMT(CFTimeZoneRef zone, CFAbsoluteTime time);
CF_EXPORT CFStringRef CFTimeZoneCopyAbbreviation(CFTimeZoneRef zone, CFAbsoluteTime time);
CF_EXPORT Boolean CFTimeZoneIsDaylightSavingTime(CFTimeZoneRef zone, CFAbsoluteTime time);
CF_EXPORT CFTimeInterval CFTimeZoneGetDaylightSavingTimeOffset(CFTimeZoneRef zone, CFAbsoluteTime time);
CF_EXPORT CFAbsoluteTime CFTimeZoneGetNextDaylightSavingTimeTransition(CFTimeZoneRef zone, CFAbsoluteTime time);

typedef CF_ENUM(CFIndex, CFTimeZoneNameStyle) {
    kCFTimeZoneNameStyleStandard,
    kCFTimeZoneNameStyleShortStandard,
    kCFTimeZoneNameStyleDaylightSaving,
    kCFTimeZoneNameStyleShortDaylightSaving,
    kCFTimeZoneNameStyleGeneric,
    kCFTimeZoneNameStyleShortGeneric
};
CF_EXPORT CFStringRef CFTimeZoneCopyLocalizedName(CFTimeZoneRef zone, CFTimeZoneNameStyle style, CFLocaleRef locale);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
