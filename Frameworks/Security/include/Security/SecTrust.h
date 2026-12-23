#pragma once
#include <TargetConditionals.h>
#include <os/availability.h>
#include <Security/SecBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <AvailabilityMacros.h>
#include <Availability.h>
#include <Security/cssmtype.h>
#include <Security/cssmapple.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) SecTrustResultType : uint32_t;
typedef enum SecTrustResultType SecTrustResultType;

enum SecTrustResultType : uint32_t {
    /// There was no evaluation, or it couldn't be done.
    kSecTrustResultInvalid API_AVAILABLE(macos(10.3)) = 0,
    /// Trusted, as the user or an exception says so.
    kSecTrustResultProceed API_AVAILABLE(macos(10.3)) = 1,
    kSecTrustResultConfirm API_DEPRECATED("No longer supported.", macos(10.3, 10.9)) = 2,
    /// Not trusted, as the user says so.
    kSecTrustResultDeny API_AVAILABLE(macos(10.3)) = 3,
    /// Trusted, and the user said nothing about it.
    kSecTrustResultUnspecified API_AVAILABLE(macos(10.3)) = 4,
    /// Not trusted, for a problem that can be accepted.
    kSecTrustResultRecoverableTrustFailure API_AVAILABLE(macos(10.3)) = 5,
    /// Not trusted, for a problem that can't be accepted.
    kSecTrustResultFatalTrustFailure API_AVAILABLE(macos(10.3)) = 6,
    /// The evaluation failed for another reason.
    kSecTrustResultOtherError API_AVAILABLE(macos(10.3)) = 7
};
#else
typedef uint32_t SecTrustResultType;

enum {
    /// There was no evaluation, or it couldn't be done.
    kSecTrustResultInvalid API_AVAILABLE(macos(10.3)) = 0,
    /// Trusted, as the user or an exception says so.
    kSecTrustResultProceed API_AVAILABLE(macos(10.3)) = 1,
    kSecTrustResultConfirm API_DEPRECATED("No longer supported.", macos(10.3, 10.9)) = 2,
    /// Not trusted, as the user says so.
    kSecTrustResultDeny API_AVAILABLE(macos(10.3)) = 3,
    /// Trusted, and the user said nothing about it.
    kSecTrustResultUnspecified API_AVAILABLE(macos(10.3)) = 4,
    /// Not trusted, for a problem that can be accepted.
    kSecTrustResultRecoverableTrustFailure API_AVAILABLE(macos(10.3)) = 5,
    /// Not trusted, for a problem that can't be accepted.
    kSecTrustResultFatalTrustFailure API_AVAILABLE(macos(10.3)) = 6,
    /// The evaluation failed for another reason.
    kSecTrustResultOtherError API_AVAILABLE(macos(10.3)) = 7
};
#endif
struct __attribute__((objc_bridge(id))) __SecTrust;
typedef struct __SecTrust *SecTrustRef;
extern const CFStringRef kSecPropertyTypeTitle API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecPropertyTypeError API_AVAILABLE(macos(10.7));
extern const CFStringRef kSecTrustEvaluationDate API_AVAILABLE(macos(10.9));
extern const CFStringRef kSecTrustExtendedValidation API_AVAILABLE(macos(10.9));
extern const CFStringRef kSecTrustOrganizationName API_AVAILABLE(macos(10.9));
extern const CFStringRef kSecTrustResultValue API_AVAILABLE(macos(10.9));
extern const CFStringRef kSecTrustRevocationChecked API_AVAILABLE(macos(10.9));
extern const CFStringRef kSecTrustRevocationValidUntilDate API_AVAILABLE(macos(10.9));
extern const CFStringRef kSecTrustCertificateTransparency API_AVAILABLE(macos(10.11));
extern const CFStringRef kSecTrustCertificateTransparencyWhiteList API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
extern const CFStringRef _Nonnull kSecTrustQCStatements API_AVAILABLE(macos(15.4), ios(18.4), tvos(18.4), watchos(11.4));
extern const CFStringRef _Nonnull kSecTrustQWACValidation API_AVAILABLE(macos(15.4), ios(18.4), tvos(18.4), watchos(11.4));
typedef void (^SecTrustCallback)(SecTrustRef _Nonnull, SecTrustResultType);
/// The Core Foundation type of trusts.
CFTypeID SecTrustGetTypeID(void) API_AVAILABLE(macos(10.3));
/// Makes a trust for a certificate, others that can help to find its root, and policies.
OSStatus SecTrustCreateWithCertificates(CFTypeRef _Nonnull certificates, CFTypeRef _Nullable policies, __attribute__((cf_returns_retained)) SecTrustRef _Nullable *trust) API_AVAILABLE(macos(10.3));
/// Sets the policies of a trust.
OSStatus SecTrustSetPolicies(SecTrustRef _Nonnull trust, CFTypeRef _Nonnull policies) API_AVAILABLE(macos(10.3));
/// Gives the policies of a trust.
OSStatus SecTrustCopyPolicies(SecTrustRef _Nonnull trust, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *policies) API_AVAILABLE(macos(10.3));
/// Sets whether something may be asked over the network, which never happens here.
OSStatus SecTrustSetNetworkFetchAllowed(SecTrustRef _Nonnull trust, Boolean allowFetch) API_AVAILABLE(macos(10.9));
/// Tells whether something may be asked over the network.
OSStatus SecTrustGetNetworkFetchAllowed(SecTrustRef _Nonnull trust, Boolean * _Nonnull allowFetch) API_AVAILABLE(macos(10.9));
/// Sets the roots to trust, in place of the system's.
OSStatus SecTrustSetAnchorCertificates(SecTrustRef _Nonnull trust, CFArrayRef _Nullable anchorCertificates) API_AVAILABLE(macos(10.3));
/// Sets whether only the roots that were set are trusted, or the system's too.
OSStatus SecTrustSetAnchorCertificatesOnly(SecTrustRef _Nonnull trust, Boolean anchorCertificatesOnly) API_AVAILABLE(macos(10.6));
/// Gives the roots that SecTrustSetAnchorCertificates set.
OSStatus SecTrustCopyCustomAnchorCertificates(SecTrustRef _Nonnull trust, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *anchors) API_AVAILABLE(macos(10.5));
/// Sets the time for which certificates have to be valid, or the present for NULL.
OSStatus SecTrustSetVerifyDate(SecTrustRef _Nonnull trust, CFDateRef _Nonnull verifyDate) API_AVAILABLE(macos(10.3));
/// Gives the time for which certificates have to be valid.
CFAbsoluteTime SecTrustGetVerifyTime(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(10.6));
/// Evaluates a trust, and gives the kind of its result.
OSStatus SecTrustEvaluate(SecTrustRef _Nonnull trust, SecTrustResultType * _Nonnull result) API_DEPRECATED("No longer supported.", macos(10.3, 10.15), ios(2.0, 13.0), watchos(1.0, 6.0), tvos(2.0, 13.0));
/// Evaluates a trust, and calls a block on a queue with the kind of its result.
OSStatus SecTrustEvaluateAsync(SecTrustRef _Nonnull trust, dispatch_queue_t _Nullable queue, SecTrustCallback _Nonnull result) API_DEPRECATED("No longer supported.", macos(10.7, 10.15), ios(7.0, 13.0), watchos(1.0, 6.0), tvos(7.0, 13.0));
/// Tells whether the certificate is trusted, and gives the gravest problem if not.
__attribute__((warn_unused_result(""))) bool SecTrustEvaluateWithError(SecTrustRef _Nonnull trust, __attribute__((cf_returns_retained)) CFErrorRef _Nullable *error) API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0));
typedef void (^SecTrustWithErrorCallback)(SecTrustRef _Nonnull, bool, CFErrorRef _Nullable);
/// Evaluates a trust, and calls a block on a queue with whether it is trusted, and the error if not.
OSStatus SecTrustEvaluateAsyncWithError(SecTrustRef _Nonnull trust, dispatch_queue_t _Nonnull queue, SecTrustWithErrorCallback _Nonnull result) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Gives the kind of the last result, and evaluates the trust if there is none.
OSStatus SecTrustGetTrustResult(SecTrustRef _Nonnull trust, SecTrustResultType * _Nonnull result) API_AVAILABLE(macos(10.7));
/// Gives the public key of the first certificate.
SecKeyRef _Nullable SecTrustCopyPublicKey(SecTrustRef _Nonnull trust) API_DEPRECATED("No longer supported.", macos(10.7, 11.0), ios(2.0, 14.0), watchos(1.0, 7.0), tvos(9.0, 14.0));
/// Gives the public key of the first certificate.
SecKeyRef _Nullable SecTrustCopyKey(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0));
/// Evaluates the trust if needed, and gives the number of certificates in the chain.
CFIndex SecTrustGetCertificateCount(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(10.7));
/// Gives a certificate of the chain, where 0 is the one that is evaluated.
SecCertificateRef _Nullable SecTrustGetCertificateAtIndex(SecTrustRef _Nonnull trust, CFIndex ix) API_DEPRECATED("No longer supported.", macos(10.7, 12.0), ios(2.0, 15.0), watchos(1.0, 8.0), tvos(9.0, 15.0));
/// Gives data that says to accept the problems the certificate has now.
CFDataRef _Nullable SecTrustCopyExceptions(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(10.9));
/// Accepts the problems that SecTrustCopyExceptions noted, or none any more for NULL.
bool SecTrustSetExceptions(SecTrustRef _Nonnull trust, CFDataRef _Nullable exceptions) API_AVAILABLE(macos(10.9));
CFArrayRef _Nullable SecTrustCopyProperties(SecTrustRef _Nonnull trust) API_DEPRECATED("No longer supported.", macos(10.7, 12.0), ios(2.0, 15.0), watchos(1.0, 8.0), tvos(9.0, 15.0)) API_UNAVAILABLE(macCatalyst);
/// Gives the result of the evaluation with its details, or NULL if there was none.
CFDictionaryRef _Nullable SecTrustCopyResult(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(10.9));
/// Takes answers about revoked certificates, which are not read here.
OSStatus SecTrustSetOCSPResponse(SecTrustRef _Nonnull trust, CFTypeRef _Nullable responseData) API_AVAILABLE(macos(10.9));
/// Takes proofs that a certificate is in a public log, which are not read here.
OSStatus SecTrustSetSignedCertificateTimestamps(SecTrustRef _Nonnull trust, CFArrayRef _Nullable sctArray) API_AVAILABLE(macos(10.14.2), ios(12.1.1), tvos(12.1.1), watchos(5.1.1));
/// Evaluates the trust if needed, and gives the certificates from the first one to the root.
__attribute__((cf_returns_retained)) CFArrayRef SecTrustCopyCertificateChain(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
typedef SecTrustResultType SecTrustUserSetting API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecTrustOptionFlags : uint32_t;
typedef enum SecTrustOptionFlags SecTrustOptionFlags;

enum SecTrustOptionFlags : uint32_t {
    /// Certificates can be out of date.
    kSecTrustOptionAllowExpired = 1,
    /// The first certificate can be one of an issuer.
    kSecTrustOptionLeafIsCA = 2,
    /// Issuers that are missing can be fetched.
    kSecTrustOptionFetchIssuerFromNet = 4,
    /// The root can be out of date.
    kSecTrustOptionAllowExpiredRoot = 8,
    /// Each certificate needs an answer about revocation.
    kSecTrustOptionRequireRevPerCert = 16,
    /// The settings for certificates count.
    kSecTrustOptionUseTrustSettings = 32,
    /// Any certificate that signed itself is a root.
    kSecTrustOptionImplicitAnchors = 64
};
#else
typedef uint32_t SecTrustOptionFlags;

enum {
    /// Certificates can be out of date.
    kSecTrustOptionAllowExpired = 1,
    /// The first certificate can be one of an issuer.
    kSecTrustOptionLeafIsCA = 2,
    /// Issuers that are missing can be fetched.
    kSecTrustOptionFetchIssuerFromNet = 4,
    /// The root can be out of date.
    kSecTrustOptionAllowExpiredRoot = 8,
    /// Each certificate needs an answer about revocation.
    kSecTrustOptionRequireRevPerCert = 16,
    /// The settings for certificates count.
    kSecTrustOptionUseTrustSettings = 32,
    /// Any certificate that signed itself is a root.
    kSecTrustOptionImplicitAnchors = 64
};
#endif
/// Sets which problems don't matter.
OSStatus SecTrustSetOptions(SecTrustRef _Nonnull trustRef, SecTrustOptionFlags options) API_AVAILABLE(macos(10.7));
#if TARGET_OS_OSX
/// Sets an older action and its data.
OSStatus SecTrustSetParameters(SecTrustRef _Nonnull trustRef, CSSM_TP_ACTION action, CFDataRef _Nonnull actionData) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
#endif
/// Sets where to look for other certificates, which are only those of the trust here.
OSStatus SecTrustSetKeychains(SecTrustRef _Nonnull trust, CFTypeRef _Nullable keychainOrArray) API_DEPRECATED("No longer supported.", macos(10.3, 10.13));
#if TARGET_OS_OSX
/// Gives the kind of the result, the chain and what is known about each certificate.
OSStatus SecTrustGetResult(SecTrustRef _Nonnull trustRef, SecTrustResultType * _Nullable result, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *certChain, CSSM_TP_APPLE_EVIDENCE_INFO * _Nullable * _Nullable statusChain) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
OSStatus SecTrustGetCssmResult(SecTrustRef _Nonnull trust, CSSM_TP_VERIFY_CONTEXT_RESULT_PTR _Nullable * _Nonnull result) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
#endif
/// Gives the older number for the gravest problem.
OSStatus SecTrustGetCssmResultCode(SecTrustRef _Nonnull trust, OSStatus * _Nonnull resultCode) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
#if TARGET_OS_OSX
OSStatus SecTrustGetTPHandle(SecTrustRef _Nonnull trust, CSSM_TP_HANDLE * _Nonnull handle) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
#endif
/// Gives the roots that the system trusts.
OSStatus SecTrustCopyAnchorCertificates(__attribute__((cf_returns_retained)) CFArrayRef _Nullable *anchors) API_AVAILABLE(macos(10.3));

#ifdef __cplusplus
}
#endif
