#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFTIMEZONE__ 1

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDate.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFNotificationCenter.h>
#include <CoreFoundation/CFLocale.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFTypeID CFTimeZoneGetTypeID(void);
extern CFTimeZoneRef CFTimeZoneCopySystem(void);
extern void CFTimeZoneResetSystem(void);
extern CFTimeZoneRef CFTimeZoneCopyDefault(void);
extern void CFTimeZoneSetDefault(CFTimeZoneRef tz);
extern CFArrayRef CFTimeZoneCopyKnownNames(void);
extern CFDictionaryRef CFTimeZoneCopyAbbreviationDictionary(void);
extern void CFTimeZoneSetAbbreviationDictionary(CFDictionaryRef dict);
extern CFTimeZoneRef CFTimeZoneCreate(CFAllocatorRef allocator, CFStringRef name, CFDataRef data);
extern CFTimeZoneRef CFTimeZoneCreateWithTimeIntervalFromGMT(CFAllocatorRef allocator, CFTimeInterval ti);
extern CFTimeZoneRef CFTimeZoneCreateWithName(CFAllocatorRef allocator, CFStringRef name, Boolean tryAbbrev);
extern CFStringRef CFTimeZoneGetName(CFTimeZoneRef tz);
extern CFDataRef CFTimeZoneGetData(CFTimeZoneRef tz);
extern CFTimeInterval CFTimeZoneGetSecondsFromGMT(CFTimeZoneRef tz, CFAbsoluteTime at);
extern CFStringRef CFTimeZoneCopyAbbreviation(CFTimeZoneRef tz, CFAbsoluteTime at);
extern Boolean CFTimeZoneIsDaylightSavingTime(CFTimeZoneRef tz, CFAbsoluteTime at);
extern CFTimeInterval CFTimeZoneGetDaylightSavingTimeOffset(CFTimeZoneRef tz, CFAbsoluteTime at) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern CFAbsoluteTime CFTimeZoneGetNextDaylightSavingTimeTransition(CFTimeZoneRef tz, CFAbsoluteTime at) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFTimeZoneNameStyle : CFIndex;
typedef enum CFTimeZoneNameStyle CFTimeZoneNameStyle;

enum API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0)) CFTimeZoneNameStyle : CFIndex {
    kCFTimeZoneNameStyleStandard,
    kCFTimeZoneNameStyleShortStandard,
    kCFTimeZoneNameStyleDaylightSaving,
    kCFTimeZoneNameStyleShortDaylightSaving,
    kCFTimeZoneNameStyleGeneric,
    kCFTimeZoneNameStyleShortGeneric
};
#else
typedef CFIndex CFTimeZoneNameStyle;

enum API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0)) {
    kCFTimeZoneNameStyleStandard,
    kCFTimeZoneNameStyleShortStandard,
    kCFTimeZoneNameStyleDaylightSaving,
    kCFTimeZoneNameStyleShortDaylightSaving,
    kCFTimeZoneNameStyleGeneric,
    kCFTimeZoneNameStyleShortGeneric
};
#endif
extern CFStringRef CFTimeZoneCopyLocalizedName(CFTimeZoneRef tz, CFTimeZoneNameStyle style, CFLocaleRef locale) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFNotificationName kCFTimeZoneSystemTimeZoneDidChangeNotification API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif
