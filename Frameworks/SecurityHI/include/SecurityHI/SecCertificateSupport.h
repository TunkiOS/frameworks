#pragma once
#include <os/availability.h>

#define __SECCERTIFICATESUPPORT__ 1

#include <HIToolbox/MacWindows.h>
#include <Security/SecIdentity.h>
#include <Security/SecTrust.h>
#include <Security/cssmtype.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    typeSecIdentityRef = 'sidy'
};
OSStatus SecChooseIdentity(CFStringRef displayInfo, CFArrayRef identities, SecIdentityRef *identityRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SecChooseIdentityAsSheet(WindowRef parentWindow, EventTargetRef inTarget, CFStringRef displayInfo, CFArrayRef identities) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SecDisplayCertificate(SecCertificateRef certificate, CFArrayRef keychainList) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SecDisplayCertificateGroup(const CSSM_CERTGROUP *certificates, CFArrayRef keychainList) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SecEditTrust(CFStringRef displayInfo, SecTrustRef trust) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SecEditTrustAsSheet(WindowRef parentWindow, EventTargetRef inTarget, CFStringRef displayInfo, SecTrustRef trust) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));

#ifdef __cplusplus
}
#endif
