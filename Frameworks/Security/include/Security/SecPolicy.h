#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDictionary.h>
#include <Security/SecBase.h>
#include <Security/cssmtype.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef kSecPolicyAppleX509Basic API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyAppleSSL API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyAppleSMIME API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyAppleEAP API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyAppleIPsec API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyAppleiChat API_DEPRECATED("No longer supported.", macos(10.7, 10.9));
extern const CFStringRef kSecPolicyApplePKINITClient API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
extern const CFStringRef kSecPolicyApplePKINITServer API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
extern const CFStringRef kSecPolicyAppleCodeSigning API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyMacAppStoreReceipt API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyAppleIDValidation API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyAppleTimeStamping API_AVAILABLE(macos(10.8));
extern const CFStringRef kSecPolicyAppleRevocation API_AVAILABLE(macos(10.9));
extern const CFStringRef kSecPolicyApplePassbookSigning API_AVAILABLE(macos(10.9));
extern const CFStringRef kSecPolicyApplePayIssuerEncryption API_AVAILABLE(macos(10.11));
extern const CFStringRef _Nonnull kSecPolicyAppleSSLServer API_AVAILABLE(macos(15.4), ios(18.4), watchos(11.4), tvos(18.4));
extern const CFStringRef _Nonnull kSecPolicyAppleSSLClient API_AVAILABLE(macos(15.4), ios(18.4), watchos(11.4), tvos(18.4));
extern const CFStringRef _Nonnull kSecPolicyAppleEAPServer API_AVAILABLE(macos(15.4), ios(18.4), watchos(11.4), tvos(18.4));
extern const CFStringRef _Nonnull kSecPolicyAppleEAPClient API_AVAILABLE(macos(15.4), ios(18.4), watchos(11.4), tvos(18.4));
extern const CFStringRef _Nonnull kSecPolicyAppleIPSecServer API_AVAILABLE(macos(15.4), ios(18.4), watchos(11.4), tvos(18.4));
extern const CFStringRef _Nonnull kSecPolicyAppleIPSecClient API_AVAILABLE(macos(15.4), ios(18.4), watchos(11.4), tvos(18.4));
extern const CFStringRef kSecPolicyAppleQWACTLSBinding API_UNAVAILABLE(anyappleos) API_UNAVAILABLE(macos);
extern const CFStringRef kSecPolicyOid API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyName API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyClient API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyRevocationFlags API_AVAILABLE(macos(10.9));
extern const CFStringRef kSecPolicyTeamIdentifier API_AVAILABLE(macos(10.9));
CFTypeID SecPolicyGetTypeID(void) API_AVAILABLE(macos(10.3));
CFDictionaryRef _Nullable SecPolicyCopyProperties(SecPolicyRef _Nonnull policyRef) API_AVAILABLE(macos(10.7));
SecPolicyRef _Nonnull SecPolicyCreateBasicX509(void) API_AVAILABLE(macos(10.6));
SecPolicyRef _Nonnull SecPolicyCreateSSL(Boolean server, CFStringRef _Nullable hostname) API_AVAILABLE(macos(10.6));
__attribute__((cf_returns_retained)) SecPolicyRef SecPolicyCreateQWACTLSBinding(CFStringRef _Nonnull hostname) API_UNAVAILABLE(anyappleos) API_UNAVAILABLE(macos);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : CFOptionFlags {
    kSecRevocationOCSPMethod = (1 << 0),
    kSecRevocationCRLMethod = (1 << 1),
    kSecRevocationPreferCRL = (1 << 2),
    kSecRevocationRequirePositiveResponse = (1 << 3),
    kSecRevocationNetworkAccessDisabled = (1 << 4),
    kSecRevocationUseAnyAvailableMethod = (kSecRevocationOCSPMethod | kSecRevocationCRLMethod)
};
#else

enum {
    kSecRevocationOCSPMethod = (1 << 0),
    kSecRevocationCRLMethod = (1 << 1),
    kSecRevocationPreferCRL = (1 << 2),
    kSecRevocationRequirePositiveResponse = (1 << 3),
    kSecRevocationNetworkAccessDisabled = (1 << 4),
    kSecRevocationUseAnyAvailableMethod = (kSecRevocationOCSPMethod | kSecRevocationCRLMethod)
};
#endif
SecPolicyRef _Nullable SecPolicyCreateRevocation(CFOptionFlags revocationFlags) API_AVAILABLE(macos(10.9));
SecPolicyRef _Nullable SecPolicyCreateWithProperties(CFTypeRef _Nonnull policyIdentifier, CFDictionaryRef _Nullable properties) API_AVAILABLE(macos(10.9));
extern const CFStringRef kSecPolicyKU_DigitalSignature API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyKU_NonRepudiation API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyKU_KeyEncipherment API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyKU_DataEncipherment API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyKU_KeyAgreement API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyKU_KeyCertSign API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyKU_CRLSign API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyKU_EncipherOnly API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPolicyKU_DecipherOnly API_AVAILABLE(macos(10.7));
SecPolicyRef _Nullable SecPolicyCreateWithOID(CFTypeRef _Nonnull policyOID) API_DEPRECATED("No longer supported.", macos(10.7, 10.9));
OSStatus SecPolicyGetOID(SecPolicyRef _Nonnull policyRef, SecAsn1Oid * _Nonnull oid) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
OSStatus SecPolicyGetValue(SecPolicyRef _Nonnull policyRef, SecAsn1Item * _Nonnull value) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
OSStatus SecPolicySetValue(SecPolicyRef _Nonnull policyRef, const SecAsn1Item * _Nonnull value) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
OSStatus SecPolicySetProperties(SecPolicyRef _Nonnull policyRef, CFDictionaryRef _Nonnull properties) API_DEPRECATED("No longer supported.", macos(10.7, 10.9));
OSStatus SecPolicyGetTPHandle(SecPolicyRef _Nonnull policyRef, CSSM_TP_HANDLE * _Nonnull tpHandle) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));

#ifdef __cplusplus
}
#endif
