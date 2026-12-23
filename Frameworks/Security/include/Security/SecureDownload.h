#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <Security/SecBase.h>
#include <Security/SecTrust.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueSecureDownload;
typedef struct OpaqueSecureDownload *SecureDownloadRef;

enum {
    errSecureDownloadInvalidTicket = -20052,
    errSecureDownloadInvalidDownload = -20053
};

enum _SecureDownloadTrustCallbackResult {
    kSecureDownloadDoNotEvaluateSigner = 0,
    kSecureDownloadEvaluateSigner = 1,
    kSecureDownloadFailEvaluation = 2
};
typedef enum _SecureDownloadTrustCallbackResult SecureDownloadTrustCallbackResult API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
typedef SecureDownloadTrustCallbackResult (*SecureDownloadTrustSetupCallback)(SecTrustRef, void *) API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
typedef SecTrustResultType (*SecureDownloadTrustEvaluateCallback)(SecTrustRef, SecTrustResultType, void *) API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecureDownloadCreateWithTicket(CFDataRef ticket, SecureDownloadTrustSetupCallback setup, void *setupContext, SecureDownloadTrustEvaluateCallback evaluate, void *evaluateContext, SecureDownloadRef *downloadRef) API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecureDownloadCopyURLs(SecureDownloadRef downloadRef, CFArrayRef *urls) API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecureDownloadCopyName(SecureDownloadRef downloadRef, CFStringRef *name) API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecureDownloadCopyCreationDate(SecureDownloadRef downloadRef, CFDateRef *date) API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecureDownloadGetDownloadSize(SecureDownloadRef downloadRef, SInt64 *downloadSize) API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecureDownloadUpdateWithData(SecureDownloadRef downloadRef, CFDataRef data) API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecureDownloadFinished(SecureDownloadRef downloadRef) API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecureDownloadRelease(SecureDownloadRef downloadRef) API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecureDownloadCopyTicketLocation(CFURLRef url, CFURLRef *ticketLocation) API_DEPRECATED("No longer supported.", macos(10.5, 12.0)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
