#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDate.h>
#include <CoreFoundation/CFError.h>
#include <Availability.h>
#include <AvailabilityMacros.h>
#include <Security/SecBase.h>
#include <Security/cssmtype.h>
#include <Security/x509defs.h>

#ifdef __cplusplus
extern "C" {
#endif

CFTypeID SecCertificateGetTypeID(void) API_AVAILABLE(macos(10.3));
SecCertificateRef _Nullable SecCertificateCreateWithData(CFAllocatorRef _Nullable allocator, CFDataRef _Nonnull data) API_AVAILABLE(macos(10.6));
CFDataRef _Nonnull SecCertificateCopyData(SecCertificateRef _Nonnull certificate) API_AVAILABLE(macos(10.6));
CFStringRef _Nullable SecCertificateCopySubjectSummary(SecCertificateRef _Nonnull certificate) API_AVAILABLE(macos(10.6));
OSStatus SecCertificateCopyCommonName(SecCertificateRef _Nonnull certificate, __attribute__((cf_returns_retained)) CFStringRef _Nullable *commonName) API_AVAILABLE(macos(10.5));
OSStatus SecCertificateCopyEmailAddresses(SecCertificateRef _Nonnull certificate, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *emailAddresses) API_AVAILABLE(macos(10.5));
CFDataRef _Nullable SecCertificateCopyNormalizedIssuerSequence(SecCertificateRef _Nonnull certificate) API_AVAILABLE(macos(10.12.4));
CFDataRef _Nullable SecCertificateCopyNormalizedSubjectSequence(SecCertificateRef _Nonnull certificate) API_AVAILABLE(macos(10.12.4));
__attribute__((cf_returns_retained)) SecKeyRef SecCertificateCopyKey(SecCertificateRef _Nonnull certificate) API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
#ifndef __x86_64__
OSStatus SecCertificateCopyPublicKey(SecCertificateRef _Nonnull certificate, __attribute__((cf_returns_retained)) SecKeyRef _Nullable *key) asm("_SecCertificateCopyPublicKey$LEGACYMAC") API_DEPRECATED("No longer supported.", macos(10.3, 10.14)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
#else
OSStatus SecCertificateCopyPublicKey(SecCertificateRef _Nonnull certificate, __attribute__((cf_returns_retained)) SecKeyRef _Nullable *key) API_DEPRECATED("No longer supported.", macos(10.3, 10.14)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
#endif
CFDataRef _Nullable SecCertificateCopySerialNumberData(SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
CFDateRef _Nullable SecCertificateCopyNotValidBeforeDate(SecCertificateRef _Nonnull certificate) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
CFDateRef _Nullable SecCertificateCopyNotValidAfterDate(SecCertificateRef _Nonnull certificate) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
#ifndef __x86_64__
CFDataRef _Nullable SecCertificateCopySerialNumber(SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) asm("_SecCertificateCopySerialNumber$LEGACYMAC") API_DEPRECATED("No longer supported.", macos(10.7, 10.13)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
#else
CFDataRef _Nullable SecCertificateCopySerialNumber(SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 10.13)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
#endif

enum {
    kSecSubjectItemAttr = 'subj',
    kSecIssuerItemAttr = 'issu',
    kSecSerialNumberItemAttr = 'snbr',
    kSecPublicKeyHashItemAttr = 'hpky',
    kSecSubjectKeyIdentifierItemAttr = 'skid',
    kSecCertTypeItemAttr = 'ctyp',
    kSecCertEncodingItemAttr = 'cenc'
};
OSStatus SecCertificateCreateFromData(const SecAsn1Item * _Nonnull data, CSSM_CERT_TYPE type, CSSM_CERT_ENCODING encoding, __attribute__((cf_returns_retained)) SecCertificateRef _Nullable *certificate) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
OSStatus SecCertificateAddToKeychain(SecCertificateRef _Nonnull certificate, SecKeychainRef _Nullable keychain) API_AVAILABLE(macos(10.3));
OSStatus SecCertificateGetData(SecCertificateRef _Nonnull certificate, CSSM_DATA_PTR _Nonnull data) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
OSStatus SecCertificateGetType(SecCertificateRef _Nonnull certificate, CSSM_CERT_TYPE * _Nonnull certificateType) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
OSStatus SecCertificateGetSubject(SecCertificateRef _Nonnull certificate, const CSSM_X509_NAME * _Nullable * _Nonnull subject) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
OSStatus SecCertificateGetIssuer(SecCertificateRef _Nonnull certificate, const CSSM_X509_NAME * _Nullable * _Nonnull issuer) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
OSStatus SecCertificateGetCLHandle(SecCertificateRef _Nonnull certificate, CSSM_CL_HANDLE * _Nonnull clHandle) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
OSStatus SecCertificateGetAlgorithmID(SecCertificateRef _Nonnull certificate, const SecAsn1AlgId * _Nullable * _Nonnull algid) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
OSStatus SecCertificateCopyPreference(CFStringRef _Nonnull name, uint32 keyUsage, __attribute__((cf_returns_retained)) SecCertificateRef _Nullable *certificate) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
SecCertificateRef _Nullable SecCertificateCopyPreferred(CFStringRef _Nonnull name, CFArrayRef _Nullable keyUsage) API_AVAILABLE(macos(10.7));
OSStatus SecCertificateSetPreference(SecCertificateRef _Nonnull certificate, CFStringRef _Nonnull name, uint32 keyUsage, CFDateRef _Nullable date) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
OSStatus SecCertificateSetPreferred(SecCertificateRef _Nullable certificate, CFStringRef _Nonnull name, CFArrayRef _Nullable keyUsage) API_AVAILABLE(macos(10.7));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecKeyUsage : uint32_t;
typedef enum SecKeyUsage SecKeyUsage;

enum SecKeyUsage : uint32_t {
    kSecKeyUsageUnspecified = 0U,
    kSecKeyUsageDigitalSignature = 1U << 0,
    kSecKeyUsageNonRepudiation = 1U << 1,
    kSecKeyUsageContentCommitment = 1U << 1,
    kSecKeyUsageKeyEncipherment = 1U << 2,
    kSecKeyUsageDataEncipherment = 1U << 3,
    kSecKeyUsageKeyAgreement = 1U << 4,
    kSecKeyUsageKeyCertSign = 1U << 5,
    kSecKeyUsageCRLSign = 1U << 6,
    kSecKeyUsageEncipherOnly = 1U << 7,
    kSecKeyUsageDecipherOnly = 1U << 8,
    kSecKeyUsageCritical = 1U << 31,
    kSecKeyUsageAll = 2147483647U
};
#else
typedef uint32_t SecKeyUsage;

enum {
    kSecKeyUsageUnspecified = 0U,
    kSecKeyUsageDigitalSignature = 1U << 0,
    kSecKeyUsageNonRepudiation = 1U << 1,
    kSecKeyUsageContentCommitment = 1U << 1,
    kSecKeyUsageKeyEncipherment = 1U << 2,
    kSecKeyUsageDataEncipherment = 1U << 3,
    kSecKeyUsageKeyAgreement = 1U << 4,
    kSecKeyUsageKeyCertSign = 1U << 5,
    kSecKeyUsageCRLSign = 1U << 6,
    kSecKeyUsageEncipherOnly = 1U << 7,
    kSecKeyUsageDecipherOnly = 1U << 8,
    kSecKeyUsageCritical = 1U << 31,
    kSecKeyUsageAll = 2147483647U
};
#endif
extern const CFStringRef kSecPropertyKeyType API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyKeyLabel API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyKeyLocalizedLabel API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyKeyValue API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyTypeWarning API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyTypeSuccess API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyTypeSection API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyTypeData API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyTypeString API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyTypeURL API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyTypeDate API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyTypeArray API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
extern const CFStringRef kSecPropertyTypeNumber API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
CFDictionaryRef _Nullable SecCertificateCopyValues(SecCertificateRef _Nonnull certificate, CFArrayRef _Nullable keys, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.7));
CFStringRef _Nullable SecCertificateCopyLongDescription(CFAllocatorRef _Nullable alloc, SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.7));
CFStringRef _Nullable SecCertificateCopyShortDescription(CFAllocatorRef _Nullable alloc, SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.7));
CFDataRef _Nullable SecCertificateCopyNormalizedIssuerContent(SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 10.12.4));
CFDataRef _Nullable SecCertificateCopyNormalizedSubjectContent(SecCertificateRef _Nonnull certificate, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 10.12.4));

#ifdef __cplusplus
}
#endif
