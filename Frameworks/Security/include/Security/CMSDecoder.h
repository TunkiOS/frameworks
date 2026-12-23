#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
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
/// The Core Foundation type of decoders.
CFTypeID CMSDecoderGetTypeID(void);
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMSSignerStatus : uint32_t;
typedef enum CMSSignerStatus CMSSignerStatus;

enum CMSSignerStatus : uint32_t {
    /// The message isn't signed.
    kCMSSignerUnsigned = 0,
    /// The signature is right.
    kCMSSignerValid,
    /// The content has to be set first.
    kCMSSignerNeedsDetachedContent,
    /// The signature isn't of this content.
    kCMSSignerInvalidSignature,
    /// The certificate is missing or not trusted.
    kCMSSignerInvalidCert,
    /// There are fewer signers.
    kCMSSignerInvalidIndex
};
#else
typedef uint32_t CMSSignerStatus;

enum {
    /// The message isn't signed.
    kCMSSignerUnsigned = 0,
    /// The signature is right.
    kCMSSignerValid,
    /// The content has to be set first.
    kCMSSignerNeedsDetachedContent,
    /// The signature isn't of this content.
    kCMSSignerInvalidSignature,
    /// The certificate is missing or not trusted.
    kCMSSignerInvalidCert,
    /// There are fewer signers.
    kCMSSignerInvalidIndex
};
#endif
/// Makes a decoder for one message.
OSStatus CMSDecoderCreate(__attribute__((cf_returns_retained)) CMSDecoderRef _Nullable *cmsDecoderOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Adds bytes of a message.
OSStatus CMSDecoderUpdateMessage(CMSDecoderRef _Nonnull cmsDecoder, const void * _Nonnull msgBytes, size_t msgBytesLen) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Says that the whole message was given. It is read now.
OSStatus CMSDecoderFinalizeMessage(CMSDecoderRef _Nonnull cmsDecoder) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Sets the content that the signatures of a message without content are of.
OSStatus CMSDecoderSetDetachedContent(CMSDecoderRef _Nonnull cmsDecoder, CFDataRef _Nonnull detachedContent) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Gives the content that was set for a message without its own.
OSStatus CMSDecoderCopyDetachedContent(CMSDecoderRef _Nonnull cmsDecoder, __attribute__((cf_returns_retained)) CFDataRef _Nullable *detachedContentOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderSetSearchKeychain(CMSDecoderRef _Nonnull cmsDecoder, CFTypeRef _Nonnull keychainOrArray) API_DEPRECATED("No longer supported.", macos(10.5, 10.13)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Gives the number of signers: 0 for a message that isn't signed.
OSStatus CMSDecoderGetNumSigners(CMSDecoderRef _Nonnull cmsDecoder, size_t * _Nonnull numSignersOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Checks a signature, and with evaluateSecTrust its certificate too.
OSStatus CMSDecoderCopySignerStatus(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFTypeRef _Nonnull policyOrArray, Boolean evaluateSecTrust, CMSSignerStatus * _Nullable signerStatusOut, __attribute__((cf_returns_retained)) SecTrustRef _Nullable *secTrustOut, OSStatus * _Nullable certVerifyResultCodeOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Gives the first address for mail in a signer's certificate.
OSStatus CMSDecoderCopySignerEmailAddress(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, __attribute__((cf_returns_retained)) CFStringRef _Nullable *signerEmailAddressOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Gives the certificate of a signer.
OSStatus CMSDecoderCopySignerCert(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, __attribute__((cf_returns_retained)) SecCertificateRef _Nullable *signerCertOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Tells whether the content was encrypted. Such messages can't be read here.
OSStatus CMSDecoderIsContentEncrypted(CMSDecoderRef _Nonnull cmsDecoder, Boolean * _Nonnull isEncryptedOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Gives the identifier of the content's type, without the tag and length that DER has before it.
OSStatus CMSDecoderCopyEncapsulatedContentType(CMSDecoderRef _Nonnull cmsDecoder, __attribute__((cf_returns_retained)) CFDataRef _Nullable *eContentTypeOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Gives the certificates in a message, or NULL if there are none.
OSStatus CMSDecoderCopyAllCerts(CMSDecoderRef _Nonnull cmsDecoder, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *certsOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Gives the content that a message holds, or NULL if it is somewhere else.
OSStatus CMSDecoderCopyContent(CMSDecoderRef _Nonnull cmsDecoder, __attribute__((cf_returns_retained)) CFDataRef _Nullable *contentOut) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Gives the time that a signer says they signed at.
OSStatus CMSDecoderCopySignerSigningTime(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFAbsoluteTime * _Nonnull signingTime) API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
OSStatus CMSDecoderCopySignerTimestamp(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus CMSDecoderCopySignerTimestampWithPolicy(CMSDecoderRef _Nonnull cmsDecoder, CFTypeRef _Nullable timeStampPolicy, size_t signerIndex, CFAbsoluteTime * _Nonnull timestamp) API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus CMSDecoderCopySignerTimestampCertificates(CMSDecoderRef _Nonnull cmsDecoder, size_t signerIndex, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *certificateRefs) API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
