#pragma once
#include <TargetConditionals.h>
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFError.h>
#include <Security/SecBase.h>
#include <AvailabilityMacros.h>
#include <Security/cssmtype.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The Core Foundation type of identities.
CFTypeID SecIdentityGetTypeID(void) API_AVAILABLE(macos(10.3));
/// Makes an identity of a certificate and its private key, or gives NULL if they don't belong together.
__attribute__((cf_returns_retained)) SecIdentityRef SecIdentityCreate(CFAllocatorRef _Nullable allocator, SecCertificateRef _Nonnull certificate, SecKeyRef _Nonnull privateKey) API_AVAILABLE(macos(10.12), ios(11.2), tvos(11.2), watchos(4.2), visionos(1.0));
/// Finds the private key for a certificate in the keychain, and gives both as an identity.
OSStatus SecIdentityCreateWithCertificate(CFTypeRef _Nullable keychainOrArray, SecCertificateRef _Nonnull certificateRef, __attribute__((cf_returns_retained)) SecIdentityRef _Nullable *identityRef) API_AVAILABLE(macos(10.5));
/// Gives the certificate of an identity.
OSStatus SecIdentityCopyCertificate(SecIdentityRef _Nonnull identityRef, __attribute__((cf_returns_retained)) SecCertificateRef _Nullable *certificateRef) API_AVAILABLE(macos(10.3));
/// Gives the private key of an identity.
OSStatus SecIdentityCopyPrivateKey(SecIdentityRef _Nonnull identityRef, __attribute__((cf_returns_retained)) SecKeyRef _Nullable *privateKeyRef) API_AVAILABLE(macos(10.3));
#if TARGET_OS_OSX
/// Gives the identity that is preferred for a name.
OSStatus SecIdentityCopyPreference(CFStringRef _Nonnull name, CSSM_KEYUSE keyUsage, CFArrayRef _Nullable validIssuers, __attribute__((cf_returns_retained)) SecIdentityRef _Nullable *identity) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
#endif
/// Gives the identity that is preferred for a name, or NULL.
SecIdentityRef _Nullable SecIdentityCopyPreferred(CFStringRef _Nonnull name, CFArrayRef _Nullable keyUsage, CFArrayRef _Nullable validIssuers) API_AVAILABLE(macos(10.7));
#if TARGET_OS_OSX
OSStatus SecIdentitySetPreference(SecIdentityRef _Nonnull identity, CFStringRef _Nonnull name, CSSM_KEYUSE keyUsage) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
#endif
OSStatus SecIdentitySetPreferred(SecIdentityRef _Nullable identity, CFStringRef _Nonnull name, CFArrayRef _Nullable keyUsage) API_AVAILABLE(macos(10.7));
OSStatus SecIdentityCopySystemIdentity(CFStringRef _Nonnull domain, __attribute__((cf_returns_retained)) SecIdentityRef _Nullable *idRef, __attribute__((cf_returns_retained)) CFStringRef _Nullable *actualDomain) API_AVAILABLE(macos(10.5));
OSStatus SecIdentitySetSystemIdentity(CFStringRef _Nonnull domain, SecIdentityRef _Nullable idRef) API_AVAILABLE(macos(10.5));
extern const CFStringRef kSecIdentityDomainDefault API_AVAILABLE(macos(10.5));
extern const CFStringRef kSecIdentityDomainKerberosKDC API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
