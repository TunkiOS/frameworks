#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFURL.h>
#include <AvailabilityMacros.h>

typedef CFTypeRef SKDocumentRef;

#ifdef __cplusplus
extern "C" {
#endif

extern CFTypeID SKDocumentGetTypeID(void) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKDocumentRef SKDocumentCreateWithURL(CFURLRef inURL) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFURLRef SKDocumentCopyURL(SKDocumentRef inDocument) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKDocumentRef SKDocumentCreate(CFStringRef inScheme, SKDocumentRef inParent, CFStringRef inName) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFStringRef SKDocumentGetSchemeName(SKDocumentRef inDocument) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFStringRef SKDocumentGetName(SKDocumentRef inDocument) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKDocumentRef SKDocumentGetParent(SKDocumentRef inDocument) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
