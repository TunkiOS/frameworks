#pragma once
#include <TargetConditionals.h>
#include <os/availability.h>
#include <Security/SecBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDictionary.h>
#include <Security/cssmtype.h>
#include <Security/SecAccess.h>
#include <Security/SecKeychain.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) SecExternalFormat : uint32_t;
typedef enum SecExternalFormat SecExternalFormat;

enum SecExternalFormat : uint32_t {
    kSecFormatUnknown = 0,
    kSecFormatOpenSSL,
    kSecFormatSSH,
    kSecFormatBSAFE,
    kSecFormatRawKey,
    kSecFormatWrappedPKCS8,
    kSecFormatWrappedOpenSSL,
    kSecFormatWrappedSSH,
    kSecFormatWrappedLSH,
    kSecFormatX509Cert,
    kSecFormatPEMSequence,
    kSecFormatPKCS7,
    kSecFormatPKCS12,
    kSecFormatNetscapeCertSequence,
    kSecFormatSSHv2
};
#else
typedef uint32_t SecExternalFormat;

enum {
    kSecFormatUnknown = 0,
    kSecFormatOpenSSL,
    kSecFormatSSH,
    kSecFormatBSAFE,
    kSecFormatRawKey,
    kSecFormatWrappedPKCS8,
    kSecFormatWrappedOpenSSL,
    kSecFormatWrappedSSH,
    kSecFormatWrappedLSH,
    kSecFormatX509Cert,
    kSecFormatPEMSequence,
    kSecFormatPKCS7,
    kSecFormatPKCS12,
    kSecFormatNetscapeCertSequence,
    kSecFormatSSHv2
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecExternalItemType : uint32_t;
typedef enum SecExternalItemType SecExternalItemType;

enum SecExternalItemType : uint32_t {
    kSecItemTypeUnknown,
    kSecItemTypePrivateKey,
    kSecItemTypePublicKey,
    kSecItemTypeSessionKey,
    kSecItemTypeCertificate,
    kSecItemTypeAggregate
};
#else
typedef uint32_t SecExternalItemType;

enum {
    kSecItemTypeUnknown,
    kSecItemTypePrivateKey,
    kSecItemTypePublicKey,
    kSecItemTypeSessionKey,
    kSecItemTypeCertificate,
    kSecItemTypeAggregate
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecItemImportExportFlags : uint32_t;
typedef enum SecItemImportExportFlags SecItemImportExportFlags;

enum SecItemImportExportFlags : uint32_t {
    kSecItemPemArmour = 1
};
#else
typedef uint32_t SecItemImportExportFlags;

enum {
    kSecItemPemArmour = 1
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecKeyImportExportFlags : uint32_t;
typedef enum SecKeyImportExportFlags SecKeyImportExportFlags;

enum SecKeyImportExportFlags : uint32_t {
    kSecKeyImportOnlyOne = 1,
    kSecKeySecurePassphrase = 2,
    kSecKeyNoAccessControl = 4
};
#else
typedef uint32_t SecKeyImportExportFlags;

enum {
    kSecKeyImportOnlyOne = 1,
    kSecKeySecurePassphrase = 2,
    kSecKeyNoAccessControl = 4
};
#endif

#define SEC_KEY_IMPORT_EXPORT_PARAMS_VERSION 0

#if TARGET_OS_OSX
typedef struct API_UNAVAILABLE(ios, watchos, tvos, macCatalyst) {
    uint32_t version;
    SecKeyImportExportFlags flags;
    CFTypeRef _Nullable passphrase;
    CFStringRef _Nonnull alertTitle;
    CFStringRef _Nonnull alertPrompt;
    SecAccessRef _Nullable accessRef;
    CSSM_KEYUSE keyUsage;
    CSSM_KEYATTR_FLAGS keyAttributes;
} SecKeyImportExportParameters API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
#endif

typedef struct API_UNAVAILABLE(ios, watchos, tvos, macCatalyst) {
    uint32_t version;
    SecKeyImportExportFlags flags;
    CFTypeRef _Nullable passphrase;
    CFStringRef _Nullable alertTitle;
    CFStringRef _Nullable alertPrompt;
    SecAccessRef _Nullable accessRef;
    CFArrayRef _Nullable keyUsage;
    CFArrayRef _Nullable keyAttributes;
} SecItemImportExportKeyParameters API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
#if TARGET_OS_OSX
OSStatus SecKeychainItemExport(CFTypeRef _Nonnull keychainItemOrArray, SecExternalFormat outputFormat, SecItemImportExportFlags flags, const SecKeyImportExportParameters * _Nullable keyParams, __attribute__((cf_returns_retained)) CFDataRef _Nullable *exportedData) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
#endif
OSStatus SecItemExport(CFTypeRef _Nonnull secItemOrArray, SecExternalFormat outputFormat, SecItemImportExportFlags flags, const SecItemImportExportKeyParameters * _Nullable keyParams, __attribute__((cf_returns_retained)) CFDataRef _Nullable *exportedData) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
#if TARGET_OS_OSX
OSStatus SecKeychainItemImport(CFDataRef _Nonnull importedData, CFStringRef _Nullable fileNameOrExtension, SecExternalFormat * _Nullable inputFormat, SecExternalItemType * _Nullable itemType, SecItemImportExportFlags flags, const SecKeyImportExportParameters * _Nullable keyParams, SecKeychainRef _Nullable importKeychain, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *outItems) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
#endif
OSStatus SecItemImport(CFDataRef _Nonnull importedData, CFStringRef _Nullable fileNameOrExtension, SecExternalFormat * _Nullable inputFormat, SecExternalItemType * _Nullable itemType, SecItemImportExportFlags flags, const SecItemImportExportKeyParameters * _Nullable keyParams, SecKeychainRef _Nullable importKeychain, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *outItems) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecImportExportPassphrase API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecImportExportKeychain API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecImportExportAccess API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
extern const CFStringRef _Nonnull kSecImportToMemoryOnly API_AVAILABLE(macos(15.0), ios(18.0));
extern const CFStringRef _Nonnull kSecImportItemLabel API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecImportItemKeyID API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecImportItemTrust API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecImportItemCertChain API_AVAILABLE(macos(10.6), ios(2.0));
extern const CFStringRef _Nonnull kSecImportItemIdentity API_AVAILABLE(macos(10.6), ios(2.0));
/// Reads the identities in a PKCS #12 file.
OSStatus SecPKCS12Import(CFDataRef _Nonnull pkcs12_data, CFDictionaryRef _Nonnull options, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *items) API_AVAILABLE(macos(10.6), ios(2.0));

#ifdef __cplusplus
}
#endif
