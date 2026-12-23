#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <AvailabilityMacros.h>
#include <stdint.h>
#include <Security/SecBase.h>
#include <Security/cssmtype.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) _CMSEncoder;
typedef struct _CMSEncoder *CMSEncoderRef;
CFTypeID CMSEncoderGetTypeID(void) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderCreate(__attribute__((cf_returns_retained)) CMSEncoderRef _Nullable *cmsEncoderOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef _Nonnull kCMSEncoderDigestAlgorithmSHA1;
extern const CFStringRef _Nonnull kCMSEncoderDigestAlgorithmSHA256;
OSStatus CMSEncoderSetSignerAlgorithm(CMSEncoderRef _Nonnull cmsEncoder, CFStringRef _Nonnull digestAlgorithm) API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderAddSigners(CMSEncoderRef _Nonnull cmsEncoder, CFTypeRef _Nonnull signerOrArray) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderCopySigners(CMSEncoderRef _Nonnull cmsEncoder, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *signersOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderAddRecipients(CMSEncoderRef _Nonnull cmsEncoder, CFTypeRef _Nonnull recipientOrArray) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderCopyRecipients(CMSEncoderRef _Nonnull cmsEncoder, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *recipientsOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderSetHasDetachedContent(CMSEncoderRef _Nonnull cmsEncoder, Boolean detachedContent) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderGetHasDetachedContent(CMSEncoderRef _Nonnull cmsEncoder, Boolean * _Nonnull detachedContentOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderSetEncapsulatedContentType(CMSEncoderRef _Nonnull cmsEncoder, const SecAsn1Oid * _Nonnull eContentType) API_DEPRECATED("No longer supported.", macos(10.5, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus CMSEncoderSetEncapsulatedContentTypeOID(CMSEncoderRef _Nonnull cmsEncoder, CFTypeRef _Nonnull eContentTypeOID) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderCopyEncapsulatedContentType(CMSEncoderRef _Nonnull cmsEncoder, __attribute__((cf_returns_retained)) CFDataRef _Nullable *eContentTypeOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderAddSupportingCerts(CMSEncoderRef _Nonnull cmsEncoder, CFTypeRef _Nonnull certOrArray) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderCopySupportingCerts(CMSEncoderRef _Nonnull cmsEncoder, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *certsOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CMSSignedAttributes : uint32_t;
typedef enum CMSSignedAttributes CMSSignedAttributes;

enum CMSSignedAttributes : uint32_t {
    kCMSAttrNone = 0,
    kCMSAttrSmimeCapabilities = 1,
    kCMSAttrSmimeEncryptionKeyPrefs = 2,
    kCMSAttrSmimeMSEncryptionKeyPrefs = 4,
    kCMSAttrSigningTime = 8,
    kCMSAttrAppleCodesigningHashAgility = 16,
    kCMSAttrAppleCodesigningHashAgilityV2 = 32,
    kCMSAttrAppleExpirationTime = 64
};
#else
typedef uint32_t CMSSignedAttributes;

enum {
    kCMSAttrNone = 0,
    kCMSAttrSmimeCapabilities = 1,
    kCMSAttrSmimeEncryptionKeyPrefs = 2,
    kCMSAttrSmimeMSEncryptionKeyPrefs = 4,
    kCMSAttrSigningTime = 8,
    kCMSAttrAppleCodesigningHashAgility = 16,
    kCMSAttrAppleCodesigningHashAgilityV2 = 32,
    kCMSAttrAppleExpirationTime = 64
};
#endif
OSStatus CMSEncoderAddSignedAttributes(CMSEncoderRef _Nonnull cmsEncoder, CMSSignedAttributes signedAttributes) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMSCertificateChainMode : uint32_t;
typedef enum CMSCertificateChainMode CMSCertificateChainMode;

enum CMSCertificateChainMode : uint32_t {
    kCMSCertificateNone = 0,
    kCMSCertificateSignerOnly,
    kCMSCertificateChain,
    kCMSCertificateChainWithRoot,
    kCMSCertificateChainWithRootOrFail
};
#else
typedef uint32_t CMSCertificateChainMode;

enum {
    kCMSCertificateNone = 0,
    kCMSCertificateSignerOnly,
    kCMSCertificateChain,
    kCMSCertificateChainWithRoot,
    kCMSCertificateChainWithRootOrFail
};
#endif
OSStatus CMSEncoderSetCertificateChainMode(CMSEncoderRef _Nonnull cmsEncoder, CMSCertificateChainMode chainMode) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderGetCertificateChainMode(CMSEncoderRef _Nonnull cmsEncoder, CMSCertificateChainMode * _Nonnull chainModeOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderUpdateContent(CMSEncoderRef _Nonnull cmsEncoder, const void * _Nonnull content, size_t contentLen) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderCopyEncodedContent(CMSEncoderRef _Nonnull cmsEncoder, __attribute__((cf_returns_retained)) CFDataRef _Nullable *encodedContentOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncode(CFTypeRef _Nullable signers, CFTypeRef _Nullable recipients, const SecAsn1Oid * _Nullable eContentType, Boolean detachedContent, CMSSignedAttributes signedAttributes, const void * _Nonnull content, size_t contentLen, __attribute__((cf_returns_retained)) CFDataRef _Nullable *encodedContentOut) API_DEPRECATED("No longer supported.", macos(10.5, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus CMSEncodeContent(CFTypeRef _Nullable signers, CFTypeRef _Nullable recipients, CFTypeRef _Nullable eContentTypeOID, Boolean detachedContent, CMSSignedAttributes signedAttributes, const void * _Nonnull content, size_t contentLen, __attribute__((cf_returns_retained)) CFDataRef _Nullable *encodedContentOut) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSEncoderCopySignerTimestamp(CMSEncoderRef _Nonnull cmsEncoder, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus CMSEncoderCopySignerTimestampWithPolicy(CMSEncoderRef _Nonnull cmsEncoder, CFTypeRef _Nullable timeStampPolicy, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
