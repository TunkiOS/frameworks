#pragma once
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
    kSecTrustResultInvalid API_AVAILABLE(macos(10.3)) = 0,
    kSecTrustResultProceed API_AVAILABLE(macos(10.3)) = 1,
    kSecTrustResultConfirm API_DEPRECATED("No longer supported.", macos(10.3, 10.9)) = 2,
    kSecTrustResultDeny API_AVAILABLE(macos(10.3)) = 3,
    kSecTrustResultUnspecified API_AVAILABLE(macos(10.3)) = 4,
    kSecTrustResultRecoverableTrustFailure API_AVAILABLE(macos(10.3)) = 5,
    kSecTrustResultFatalTrustFailure API_AVAILABLE(macos(10.3)) = 6,
    kSecTrustResultOtherError API_AVAILABLE(macos(10.3)) = 7
};
#else
typedef uint32_t SecTrustResultType;

enum {
    kSecTrustResultInvalid API_AVAILABLE(macos(10.3)) = 0,
    kSecTrustResultProceed API_AVAILABLE(macos(10.3)) = 1,
    kSecTrustResultConfirm API_DEPRECATED("No longer supported.", macos(10.3, 10.9)) = 2,
    kSecTrustResultDeny API_AVAILABLE(macos(10.3)) = 3,
    kSecTrustResultUnspecified API_AVAILABLE(macos(10.3)) = 4,
    kSecTrustResultRecoverableTrustFailure API_AVAILABLE(macos(10.3)) = 5,
    kSecTrustResultFatalTrustFailure API_AVAILABLE(macos(10.3)) = 6,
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
CFTypeID SecTrustGetTypeID(void) API_AVAILABLE(macos(10.3));
OSStatus SecTrustCreateWithCertificates(CFTypeRef _Nonnull certificates, CFTypeRef _Nullable policies, __attribute__((cf_returns_retained)) SecTrustRef _Nullable *trust) API_AVAILABLE(macos(10.3));
OSStatus SecTrustSetPolicies(SecTrustRef _Nonnull trust, CFTypeRef _Nonnull policies) API_AVAILABLE(macos(10.3));
OSStatus SecTrustCopyPolicies(SecTrustRef _Nonnull trust, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *policies) API_AVAILABLE(macos(10.3));
OSStatus SecTrustSetNetworkFetchAllowed(SecTrustRef _Nonnull trust, Boolean allowFetch) API_AVAILABLE(macos(10.9));
OSStatus SecTrustGetNetworkFetchAllowed(SecTrustRef _Nonnull trust, Boolean * _Nonnull allowFetch) API_AVAILABLE(macos(10.9));
OSStatus SecTrustSetAnchorCertificates(SecTrustRef _Nonnull trust, CFArrayRef _Nullable anchorCertificates) API_AVAILABLE(macos(10.3));
OSStatus SecTrustSetAnchorCertificatesOnly(SecTrustRef _Nonnull trust, Boolean anchorCertificatesOnly) API_AVAILABLE(macos(10.6));
OSStatus SecTrustCopyCustomAnchorCertificates(SecTrustRef _Nonnull trust, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *anchors) API_AVAILABLE(macos(10.5));
OSStatus SecTrustSetVerifyDate(SecTrustRef _Nonnull trust, CFDateRef _Nonnull verifyDate) API_AVAILABLE(macos(10.3));
CFAbsoluteTime SecTrustGetVerifyTime(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(10.6));
OSStatus SecTrustEvaluate(SecTrustRef _Nonnull trust, SecTrustResultType * _Nonnull result) API_DEPRECATED("No longer supported.", macos(10.3, 10.15), ios(2.0, 13.0), watchos(1.0, 6.0), tvos(2.0, 13.0));
OSStatus SecTrustEvaluateAsync(SecTrustRef _Nonnull trust, dispatch_queue_t _Nullable queue, SecTrustCallback _Nonnull result) API_DEPRECATED("No longer supported.", macos(10.7, 10.15), ios(7.0, 13.0), watchos(1.0, 6.0), tvos(7.0, 13.0));
__attribute__((warn_unused_result(""))) bool SecTrustEvaluateWithError(SecTrustRef _Nonnull trust, __attribute__((cf_returns_retained)) CFErrorRef _Nullable *error) API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0));
typedef void (^SecTrustWithErrorCallback)(SecTrustRef _Nonnull, bool, CFErrorRef _Nullable);
OSStatus SecTrustEvaluateAsyncWithError(SecTrustRef _Nonnull trust, dispatch_queue_t _Nonnull queue, SecTrustWithErrorCallback _Nonnull result) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
OSStatus SecTrustGetTrustResult(SecTrustRef _Nonnull trust, SecTrustResultType * _Nonnull result) API_AVAILABLE(macos(10.7));
SecKeyRef _Nullable SecTrustCopyPublicKey(SecTrustRef _Nonnull trust) API_DEPRECATED("No longer supported.", macos(10.7, 11.0), ios(2.0, 14.0), watchos(1.0, 7.0), tvos(9.0, 14.0));
SecKeyRef _Nullable SecTrustCopyKey(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0));
CFIndex SecTrustGetCertificateCount(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(10.7));
SecCertificateRef _Nullable SecTrustGetCertificateAtIndex(SecTrustRef _Nonnull trust, CFIndex ix) API_DEPRECATED("No longer supported.", macos(10.7, 12.0), ios(2.0, 15.0), watchos(1.0, 8.0), tvos(9.0, 15.0));
CFDataRef _Nullable SecTrustCopyExceptions(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(10.9));
bool SecTrustSetExceptions(SecTrustRef _Nonnull trust, CFDataRef _Nullable exceptions) API_AVAILABLE(macos(10.9));
CFArrayRef _Nullable SecTrustCopyProperties(SecTrustRef _Nonnull trust) API_DEPRECATED("No longer supported.", macos(10.7, 12.0), ios(2.0, 15.0), watchos(1.0, 8.0), tvos(9.0, 15.0)) API_UNAVAILABLE(macCatalyst);
CFDictionaryRef _Nullable SecTrustCopyResult(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(10.9));
OSStatus SecTrustSetOCSPResponse(SecTrustRef _Nonnull trust, CFTypeRef _Nullable responseData) API_AVAILABLE(macos(10.9));
OSStatus SecTrustSetSignedCertificateTimestamps(SecTrustRef _Nonnull trust, CFArrayRef _Nullable sctArray) API_AVAILABLE(macos(10.14.2), ios(12.1.1), tvos(12.1.1), watchos(5.1.1));
__attribute__((cf_returns_retained)) CFArrayRef SecTrustCopyCertificateChain(SecTrustRef _Nonnull trust) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
typedef SecTrustResultType SecTrustUserSetting API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecTrustOptionFlags : uint32_t;
typedef enum SecTrustOptionFlags SecTrustOptionFlags;

enum SecTrustOptionFlags : uint32_t {
    kSecTrustOptionAllowExpired = 1,
    kSecTrustOptionLeafIsCA = 2,
    kSecTrustOptionFetchIssuerFromNet = 4,
    kSecTrustOptionAllowExpiredRoot = 8,
    kSecTrustOptionRequireRevPerCert = 16,
    kSecTrustOptionUseTrustSettings = 32,
    kSecTrustOptionImplicitAnchors = 64
};
#else
typedef uint32_t SecTrustOptionFlags;

enum {
    kSecTrustOptionAllowExpired = 1,
    kSecTrustOptionLeafIsCA = 2,
    kSecTrustOptionFetchIssuerFromNet = 4,
    kSecTrustOptionAllowExpiredRoot = 8,
    kSecTrustOptionRequireRevPerCert = 16,
    kSecTrustOptionUseTrustSettings = 32,
    kSecTrustOptionImplicitAnchors = 64
};
#endif
OSStatus SecTrustSetOptions(SecTrustRef _Nonnull trustRef, SecTrustOptionFlags options) API_AVAILABLE(macos(10.7));
OSStatus SecTrustSetParameters(SecTrustRef _Nonnull trustRef, CSSM_TP_ACTION action, CFDataRef _Nonnull actionData) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
OSStatus SecTrustSetKeychains(SecTrustRef _Nonnull trust, CFTypeRef _Nullable keychainOrArray) API_DEPRECATED("No longer supported.", macos(10.3, 10.13));
OSStatus SecTrustGetResult(SecTrustRef _Nonnull trustRef, SecTrustResultType * _Nullable result, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *certChain, CSSM_TP_APPLE_EVIDENCE_INFO * _Nullable * _Nullable statusChain) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
OSStatus SecTrustGetCssmResult(SecTrustRef _Nonnull trust, CSSM_TP_VERIFY_CONTEXT_RESULT_PTR _Nullable * _Nonnull result) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
OSStatus SecTrustGetCssmResultCode(SecTrustRef _Nonnull trust, OSStatus * _Nonnull resultCode) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
OSStatus SecTrustGetTPHandle(SecTrustRef _Nonnull trust, CSSM_TP_HANDLE * _Nonnull handle) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));
OSStatus SecTrustCopyAnchorCertificates(__attribute__((cf_returns_retained)) CFArrayRef _Nullable *anchors) API_AVAILABLE(macos(10.3));

#ifdef __cplusplus
}
#endif
