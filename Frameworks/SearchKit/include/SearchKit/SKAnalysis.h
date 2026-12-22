#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFString.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef kSKMinTermLength API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern const CFStringRef kSKSubstitutions API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern const CFStringRef kSKStopWords API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern const CFStringRef kSKProximityIndexing API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern const CFStringRef kSKMaximumTerms API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern const CFStringRef kSKTermChars API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern const CFStringRef kSKStartTermChars API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern const CFStringRef kSKEndTermChars API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern const CFStringRef kSKLanguageTypes API_DEPRECATED("No longer supported.", macos(10.3, 10.4)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
