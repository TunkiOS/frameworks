#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <Security/SecCertificate.h>
#include <Security/SecTrust.h>
#include <AvailabilityMacros.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) _CMSDecoder;
typedef struct _CMSDecoder *CMSDecoderRef;
CFTypeID CMSDecoderGetTypeID(void);
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMSSignerStatus : uint32_t;
typedef enum CMSSignerStatus CMSSignerStatus;

enum CMSSignerStatus : uint32_t {
    kCMSSignerUnsigned = 0,
    kCMSSignerValid,
    kCMSSignerNeedsDetachedContent,
    kCMSSignerInvalidSignature,
    kCMSSignerInvalidCert,
    kCMSSignerInvalidIndex
};
#else
typedef uint32_t CMSSignerStatus;

enum {
    kCMSSignerUnsigned = 0,
    kCMSSignerValid,
    kCMSSignerNeedsDetachedContent,
    kCMSSignerInvalidSignature,
    kCMSSignerInvalidCert,
    kCMSSignerInvalidIndex
};
#endif
OSStatus CMSDecoderCreate(__attribute__((cf_returns_retained)) CMSDecoderRef _Nullable *cmsDecoderOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderUpdateMessage(CMSDecoderRef _Nonnull cmsDecoder, const void * _Nonnull msgBytes, size_t msgBytesLen) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderFinalizeMessage(CMSDecoderRef _Nonnull cmsDecoder) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderSetDetachedContent(CMSDecoderRef _Nonnull cmsDecoder, CFDataRef _Nonnull detachedContent) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderCopyDetachedContent(CMSDecoderRef _Nonnull cmsDecoder, __attribute__((cf_returns_retained)) CFDataRef _Nullable *detachedContentOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderSetSearchKeychain(CMSDecoderRef _Nonnull cmsDecoder, CFTypeRef _Nonnull keychainOrArray) API_DEPRECATED("No longer supported.", macos(10.5, 10.13)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus CMSDecoderGetNumSigners(CMSDecoderRef _Nonnull cmsDecoder, size_t * _Nonnull numSignersOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderCopySignerStatus(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFTypeRef _Nonnull policyOrArray, Boolean evaluateSecTrust, CMSSignerStatus * _Nullable signerStatusOut, __attribute__((cf_returns_retained)) SecTrustRef _Nullable *secTrustOut, OSStatus * _Nullable certVerifyResultCodeOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderCopySignerEmailAddress(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, __attribute__((cf_returns_retained)) CFStringRef _Nullable *signerEmailAddressOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderCopySignerCert(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, __attribute__((cf_returns_retained)) SecCertificateRef _Nullable *signerCertOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderIsContentEncrypted(CMSDecoderRef _Nonnull cmsDecoder, Boolean * _Nonnull isEncryptedOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderCopyEncapsulatedContentType(CMSDecoderRef _Nonnull cmsDecoder, __attribute__((cf_returns_retained)) CFDataRef _Nullable *eContentTypeOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderCopyAllCerts(CMSDecoderRef _Nonnull cmsDecoder, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *certsOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderCopyContent(CMSDecoderRef _Nonnull cmsDecoder, __attribute__((cf_returns_retained)) CFDataRef _Nullable *contentOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderCopySignerSigningTime(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFAbsoluteTime * _Nonnull signingTime) API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderCopySignerTimestamp(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus CMSDecoderCopySignerTimestampWithPolicy(CMSDecoderRef _Nonnull cmsDecoder, CFTypeRef _Nullable timeStampPolicy, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus CMSDecoderCopySignerTimestampCertificates(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *certificateRefs) API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
