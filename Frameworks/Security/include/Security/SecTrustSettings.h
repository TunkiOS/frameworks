#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreFoundation/CFArray.h>
#include <Security/SecBase.h>
#include <Security/SecCertificate.h>
#include <Security/SecKeychain.h>
#include <Security/SecPolicy.h>
#include <Security/cssmtype.h>

#define kSecTrustSettingsPolicy CFSTR("kSecTrustSettingsPolicy")
#define kSecTrustSettingsApplication CFSTR("kSecTrustSettingsApplication")
#define kSecTrustSettingsPolicyString CFSTR("kSecTrustSettingsPolicyString")
#define kSecTrustSettingsKeyUsage CFSTR("kSecTrustSettingsKeyUsage")
#define kSecTrustSettingsAllowedError CFSTR("kSecTrustSettingsAllowedError")
#define kSecTrustSettingsResult CFSTR("kSecTrustSettingsResult")

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecTrustSettingsKeyUsage : uint32_t;
typedef enum SecTrustSettingsKeyUsage SecTrustSettingsKeyUsage;

enum SecTrustSettingsKeyUsage : uint32_t {
    kSecTrustSettingsKeyUseSignature = 1,
    kSecTrustSettingsKeyUseEnDecryptData = 2,
    kSecTrustSettingsKeyUseEnDecryptKey = 4,
    kSecTrustSettingsKeyUseSignCert = 8,
    kSecTrustSettingsKeyUseSignRevocation = 16,
    kSecTrustSettingsKeyUseKeyExchange = 32,
    kSecTrustSettingsKeyUseAny = 4294967295U
};
#else
typedef uint32_t SecTrustSettingsKeyUsage;

enum {
    kSecTrustSettingsKeyUseSignature = 1,
    kSecTrustSettingsKeyUseEnDecryptData = 2,
    kSecTrustSettingsKeyUseEnDecryptKey = 4,
    kSecTrustSettingsKeyUseSignCert = 8,
    kSecTrustSettingsKeyUseSignRevocation = 16,
    kSecTrustSettingsKeyUseKeyExchange = 32,
    kSecTrustSettingsKeyUseAny = 4294967295U
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecTrustSettingsResult : uint32_t;
typedef enum SecTrustSettingsResult SecTrustSettingsResult;

enum SecTrustSettingsResult : uint32_t {
    kSecTrustSettingsResultInvalid = 0,
    kSecTrustSettingsResultTrustRoot,
    kSecTrustSettingsResultTrustAsRoot,
    kSecTrustSettingsResultDeny,
    kSecTrustSettingsResultUnspecified
};
#else
typedef uint32_t SecTrustSettingsResult;

enum {
    kSecTrustSettingsResultInvalid = 0,
    kSecTrustSettingsResultTrustRoot,
    kSecTrustSettingsResultTrustAsRoot,
    kSecTrustSettingsResultDeny,
    kSecTrustSettingsResultUnspecified
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecTrustSettingsDomain : uint32_t;
typedef enum SecTrustSettingsDomain SecTrustSettingsDomain;

enum SecTrustSettingsDomain : uint32_t {
    kSecTrustSettingsDomainUser = 0,
    kSecTrustSettingsDomainAdmin,
    kSecTrustSettingsDomainSystem
};
#else
typedef uint32_t SecTrustSettingsDomain;

enum {
    kSecTrustSettingsDomainUser = 0,
    kSecTrustSettingsDomainAdmin,
    kSecTrustSettingsDomainSystem
};
#endif

#define kSecTrustSettingsDefaultRootCertSetting ((SecCertificateRef)-1)

/// Gives the settings of a certificate in a domain.
OSStatus SecTrustSettingsCopyTrustSettings(SecCertificateRef _Nonnull certRef, SecTrustSettingsDomain domain, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *trustSettings);
OSStatus SecTrustSettingsSetTrustSettings(SecCertificateRef _Nonnull certRef, SecTrustSettingsDomain domain, CFTypeRef _Nullable trustSettingsDictOrArray);
OSStatus SecTrustSettingsRemoveTrustSettings(SecCertificateRef _Nonnull certRef, SecTrustSettingsDomain domain);
/// Gives the certificates that have settings in a domain.
OSStatus SecTrustSettingsCopyCertificates(SecTrustSettingsDomain domain, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *certArray);
OSStatus SecTrustSettingsCopyModificationDate(SecCertificateRef _Nonnull certRef, SecTrustSettingsDomain domain, __attribute__((cf_returns_retained)) CFDateRef _Nullable *modificationDate);
OSStatus SecTrustSettingsCreateExternalRepresentation(SecTrustSettingsDomain domain, __attribute__((cf_returns_retained)) CFDataRef _Nullable *trustSettings);
OSStatus SecTrustSettingsImportExternalRepresentation(SecTrustSettingsDomain domain, CFDataRef _Nonnull trustSettings);

#ifdef __cplusplus
}
#endif
#endif
