#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <TargetConditionals.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kSecCSMaxSignatures = 2
};
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    errSecCSUnimplemented = -67072,
    errSecCSInvalidObjectRef = -67071,
    errSecCSInvalidFlags = -67070,
    errSecCSObjectRequired = -67069,
    errSecCSStaticCodeNotFound = -67068,
    errSecCSUnsupportedGuestAttributes = -67067,
    errSecCSInvalidAttributeValues = -67066,
    errSecCSNoSuchCode = -67065,
    errSecCSMultipleGuests = -67064,
    errSecCSGuestInvalid = -67063,
    errSecCSUnsigned = -67062,
    errSecCSSignatureFailed = -67061,
    errSecCSSignatureNotVerifiable = -67060,
    errSecCSSignatureUnsupported = -67059,
    errSecCSBadDictionaryFormat = -67058,
    errSecCSResourcesNotSealed = -67057,
    errSecCSResourcesNotFound = -67056,
    errSecCSResourcesInvalid = -67055,
    errSecCSBadResource = -67054,
    errSecCSResourceRulesInvalid = -67053,
    errSecCSReqInvalid = -67052,
    errSecCSReqUnsupported = -67051,
    errSecCSReqFailed = -67050,
    errSecCSBadObjectFormat = -67049,
    errSecCSInternalError = -67048,
    errSecCSHostReject = -67047,
    errSecCSNotAHost = -67046,
    errSecCSSignatureInvalid = -67045,
    errSecCSHostProtocolRelativePath = -67044,
    errSecCSHostProtocolContradiction = -67043,
    errSecCSHostProtocolDedicationError = -67042,
    errSecCSHostProtocolNotProxy = -67041,
    errSecCSHostProtocolStateError = -67040,
    errSecCSHostProtocolUnrelated = -67039,
    errSecCSNotSupported = -67037,
    errSecCSCMSTooLarge = -67036,
    errSecCSHostProtocolInvalidHash = -67035,
    errSecCSStaticCodeChanged = -67034,
    errSecCSDBDenied = -67033,
    errSecCSDBAccess = -67032,
    errSecCSSigDBDenied = -67033,
    errSecCSSigDBAccess = -67032,
    errSecCSHostProtocolInvalidAttribute = -67031,
    errSecCSInfoPlistFailed = -67030,
    errSecCSNoMainExecutable = -67029,
    errSecCSBadBundleFormat = -67028,
    errSecCSNoMatches = -67027,
    errSecCSFileHardQuarantined = -67026,
    errSecCSOutdated = -67025,
    errSecCSDbCorrupt = -67024,
    errSecCSResourceDirectoryFailed = -67023,
    errSecCSUnsignedNestedCode = -67022,
    errSecCSBadNestedCode = -67021,
    errSecCSBadCallbackValue = -67020,
    errSecCSHelperFailed = -67019,
    errSecCSVetoed = -67018,
    errSecCSBadLVArch = -67017,
    errSecCSResourceNotSupported = -67016,
    errSecCSRegularFile = -67015,
    errSecCSUnsealedAppRoot = -67014,
    errSecCSWeakResourceRules = -67013,
    errSecCSDSStoreSymlink = -67012,
    errSecCSAmbiguousBundleFormat = -67011,
    errSecCSBadMainExecutable = -67010,
    errSecCSBadFrameworkVersion = -67009,
    errSecCSUnsealedFrameworkRoot = -67008,
    errSecCSWeakResourceEnvelope = -67007,
    errSecCSCancelled = -67006,
    errSecCSInvalidPlatform = -67005,
    errSecCSTooBig = -67004,
    errSecCSInvalidSymlink = -67003,
    errSecCSNotAppLike = -67002,
    errSecCSBadDiskImageFormat = -67001,
    errSecCSUnsupportedDigestAlgorithm = -67000,
    errSecCSInvalidAssociatedFileData = -66999,
    errSecCSInvalidTeamIdentifier = -66998,
    errSecCSBadTeamIdentifier = -66997,
    errSecCSSignatureUntrusted = -66996,
    errSecMultipleExecSegments = -66995,
    errSecCSInvalidEntitlements = -66994,
    errSecCSInvalidRuntimeVersion = -66993,
    errSecCSRevokedNotarization = -66992,
    errSecCSCMSConstructionFailed = -66991,
    errSecCSRemoteSignerFailed = -66990,
    errSecCSRemoteSignerFirstSlotFull = -66989,
    errSecCSRemoteSignerSecondSlotFull = -66988,
    errSecCSUnsupportedAlgorithm = -66987,
    errSecCSMultipleSelfSigning = -66986,
    errSecCSDetachedCertificates = -66985
};
#else

enum {
    errSecCSUnimplemented = -67072,
    errSecCSInvalidObjectRef = -67071,
    errSecCSInvalidFlags = -67070,
    errSecCSObjectRequired = -67069,
    errSecCSStaticCodeNotFound = -67068,
    errSecCSUnsupportedGuestAttributes = -67067,
    errSecCSInvalidAttributeValues = -67066,
    errSecCSNoSuchCode = -67065,
    errSecCSMultipleGuests = -67064,
    errSecCSGuestInvalid = -67063,
    errSecCSUnsigned = -67062,
    errSecCSSignatureFailed = -67061,
    errSecCSSignatureNotVerifiable = -67060,
    errSecCSSignatureUnsupported = -67059,
    errSecCSBadDictionaryFormat = -67058,
    errSecCSResourcesNotSealed = -67057,
    errSecCSResourcesNotFound = -67056,
    errSecCSResourcesInvalid = -67055,
    errSecCSBadResource = -67054,
    errSecCSResourceRulesInvalid = -67053,
    errSecCSReqInvalid = -67052,
    errSecCSReqUnsupported = -67051,
    errSecCSReqFailed = -67050,
    errSecCSBadObjectFormat = -67049,
    errSecCSInternalError = -67048,
    errSecCSHostReject = -67047,
    errSecCSNotAHost = -67046,
    errSecCSSignatureInvalid = -67045,
    errSecCSHostProtocolRelativePath = -67044,
    errSecCSHostProtocolContradiction = -67043,
    errSecCSHostProtocolDedicationError = -67042,
    errSecCSHostProtocolNotProxy = -67041,
    errSecCSHostProtocolStateError = -67040,
    errSecCSHostProtocolUnrelated = -67039,
    errSecCSNotSupported = -67037,
    errSecCSCMSTooLarge = -67036,
    errSecCSHostProtocolInvalidHash = -67035,
    errSecCSStaticCodeChanged = -67034,
    errSecCSDBDenied = -67033,
    errSecCSDBAccess = -67032,
    errSecCSSigDBDenied = -67033,
    errSecCSSigDBAccess = -67032,
    errSecCSHostProtocolInvalidAttribute = -67031,
    errSecCSInfoPlistFailed = -67030,
    errSecCSNoMainExecutable = -67029,
    errSecCSBadBundleFormat = -67028,
    errSecCSNoMatches = -67027,
    errSecCSFileHardQuarantined = -67026,
    errSecCSOutdated = -67025,
    errSecCSDbCorrupt = -67024,
    errSecCSResourceDirectoryFailed = -67023,
    errSecCSUnsignedNestedCode = -67022,
    errSecCSBadNestedCode = -67021,
    errSecCSBadCallbackValue = -67020,
    errSecCSHelperFailed = -67019,
    errSecCSVetoed = -67018,
    errSecCSBadLVArch = -67017,
    errSecCSResourceNotSupported = -67016,
    errSecCSRegularFile = -67015,
    errSecCSUnsealedAppRoot = -67014,
    errSecCSWeakResourceRules = -67013,
    errSecCSDSStoreSymlink = -67012,
    errSecCSAmbiguousBundleFormat = -67011,
    errSecCSBadMainExecutable = -67010,
    errSecCSBadFrameworkVersion = -67009,
    errSecCSUnsealedFrameworkRoot = -67008,
    errSecCSWeakResourceEnvelope = -67007,
    errSecCSCancelled = -67006,
    errSecCSInvalidPlatform = -67005,
    errSecCSTooBig = -67004,
    errSecCSInvalidSymlink = -67003,
    errSecCSNotAppLike = -67002,
    errSecCSBadDiskImageFormat = -67001,
    errSecCSUnsupportedDigestAlgorithm = -67000,
    errSecCSInvalidAssociatedFileData = -66999,
    errSecCSInvalidTeamIdentifier = -66998,
    errSecCSBadTeamIdentifier = -66997,
    errSecCSSignatureUntrusted = -66996,
    errSecMultipleExecSegments = -66995,
    errSecCSInvalidEntitlements = -66994,
    errSecCSInvalidRuntimeVersion = -66993,
    errSecCSRevokedNotarization = -66992,
    errSecCSCMSConstructionFailed = -66991,
    errSecCSRemoteSignerFailed = -66990,
    errSecCSRemoteSignerFirstSlotFull = -66989,
    errSecCSRemoteSignerSecondSlotFull = -66988,
    errSecCSUnsupportedAlgorithm = -66987,
    errSecCSMultipleSelfSigning = -66986,
    errSecCSDetachedCertificates = -66985
};
#endif
extern const CFStringRef _Nonnull kSecCFErrorArchitecture;
extern const CFStringRef _Nonnull kSecCFErrorPattern;
extern const CFStringRef _Nonnull kSecCFErrorResourceSeal;
extern const CFStringRef _Nonnull kSecCFErrorResourceAdded;
extern const CFStringRef _Nonnull kSecCFErrorResourceAltered;
extern const CFStringRef _Nonnull kSecCFErrorResourceMissing;
extern const CFStringRef _Nonnull kSecCFErrorResourceSideband;
extern const CFStringRef _Nonnull kSecCFErrorResourceRecursive;
extern const CFStringRef _Nonnull kSecCFErrorInfoPlist;
extern const CFStringRef _Nonnull kSecCFErrorGuestAttributes;
extern const CFStringRef _Nonnull kSecCFErrorRequirementSyntax;
extern const CFStringRef _Nonnull kSecCFErrorPath;
extern const CFStringRef _Nonnull kSecCFErrorDetachedCertificates;
struct __attribute__((objc_bridge(id))) __SecCode;
typedef struct __SecCode *SecCodeRef;
struct __attribute__((objc_bridge(id))) __SecCode;
typedef const struct __SecCode *SecStaticCodeRef;
struct __attribute__((objc_bridge(id))) __SecRequirement;
typedef struct __SecRequirement *SecRequirementRef;
typedef u_int32_t SecGuestRef;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : SecGuestRef {
    kSecNoGuest = 0
};
#else

enum {
    kSecNoGuest = 0
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecCSFlags : uint32_t;
typedef enum SecCSFlags SecCSFlags;

enum SecCSFlags : uint32_t {
    kSecCSDefaultFlags = 0,
    kSecCSConsiderExpiration = 1U << 31,
    kSecCSEnforceRevocationChecks = 1 << 30,
    kSecCSNoNetworkAccess = 1 << 29,
    kSecCSReportProgress = 1 << 28,
    kSecCSCheckTrustedAnchors = 1 << 27,
    kSecCSQuickCheck = 1 << 26,
    kSecCSApplyEmbeddedPolicy = 1 << 25,
    kSecCSStripDisallowedXattrs = 1 << 24,
    kSecCSMatchGuestRequirementInKernel = 1 << 23,
    kSecCSUseClassicalSignature API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) = 1 << 22,
    kSecCSUsePostQuantumSignature API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) = 1 << 21,
    kSecCSUseSignature1 API_UNAVAILABLE(macos, ios, tvos, watchos, visionos) = kSecCSUseClassicalSignature,
    kSecCSUseSignature2 API_UNAVAILABLE(macos, ios, tvos, watchos, visionos) = kSecCSUsePostQuantumSignature
};
#else
typedef uint32_t SecCSFlags;

enum {
    kSecCSDefaultFlags = 0,
    kSecCSConsiderExpiration = 1U << 31,
    kSecCSEnforceRevocationChecks = 1 << 30,
    kSecCSNoNetworkAccess = 1 << 29,
    kSecCSReportProgress = 1 << 28,
    kSecCSCheckTrustedAnchors = 1 << 27,
    kSecCSQuickCheck = 1 << 26,
    kSecCSApplyEmbeddedPolicy = 1 << 25,
    kSecCSStripDisallowedXattrs = 1 << 24,
    kSecCSMatchGuestRequirementInKernel = 1 << 23,
    kSecCSUseClassicalSignature API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) = 1 << 22,
    kSecCSUsePostQuantumSignature API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) = 1 << 21,
    kSecCSUseSignature1 API_UNAVAILABLE(macos, ios, tvos, watchos, visionos) = kSecCSUseClassicalSignature,
    kSecCSUseSignature2 API_UNAVAILABLE(macos, ios, tvos, watchos, visionos) = kSecCSUsePostQuantumSignature
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecCodeSignatureFlags : uint32_t;
typedef enum SecCodeSignatureFlags SecCodeSignatureFlags;

enum SecCodeSignatureFlags : uint32_t {
    kSecCodeSignatureHost = 1,
    kSecCodeSignatureAdhoc = 2,
    kSecCodeSignatureForceHard = 256,
    kSecCodeSignatureForceKill = 512,
    kSecCodeSignatureForceExpiration = 1024,
    kSecCodeSignatureRestrict = 2048,
    kSecCodeSignatureEnforcement = 4096,
    kSecCodeSignatureLibraryValidation = 8192,
    kSecCodeSignatureRuntime = 65536,
    kSecCodeSignatureLinkerSigned = 131072
};
#else
typedef uint32_t SecCodeSignatureFlags;

enum {
    kSecCodeSignatureHost = 1,
    kSecCodeSignatureAdhoc = 2,
    kSecCodeSignatureForceHard = 256,
    kSecCodeSignatureForceKill = 512,
    kSecCodeSignatureForceExpiration = 1024,
    kSecCodeSignatureRestrict = 2048,
    kSecCodeSignatureEnforcement = 4096,
    kSecCodeSignatureLibraryValidation = 8192,
    kSecCodeSignatureRuntime = 65536,
    kSecCodeSignatureLinkerSigned = 131072
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecCodeStatus : uint32_t;
typedef enum SecCodeStatus SecCodeStatus;

enum SecCodeStatus : uint32_t {
    kSecCodeStatusValid = 1,
    kSecCodeStatusHard = 256,
    kSecCodeStatusKill = 512,
    kSecCodeStatusDebugged = 268435456,
    kSecCodeStatusPlatform = 67108864
};
#else
typedef uint32_t SecCodeStatus;

enum {
    kSecCodeStatusValid = 1,
    kSecCodeStatusHard = 256,
    kSecCodeStatusKill = 512,
    kSecCodeStatusDebugged = 268435456,
    kSecCodeStatusPlatform = 67108864
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecRequirementType : uint32_t;
typedef enum SecRequirementType SecRequirementType;

enum SecRequirementType : uint32_t {
    kSecHostRequirementType = 1,
    kSecGuestRequirementType = 2,
    kSecDesignatedRequirementType = 3,
    kSecLibraryRequirementType = 4,
    kSecPluginRequirementType = 5,
    kSecInvalidRequirementType,
    kSecRequirementTypeCount = kSecInvalidRequirementType
};
#else
typedef uint32_t SecRequirementType;

enum {
    kSecHostRequirementType = 1,
    kSecGuestRequirementType = 2,
    kSecDesignatedRequirementType = 3,
    kSecLibraryRequirementType = 4,
    kSecPluginRequirementType = 5,
    kSecInvalidRequirementType,
    kSecRequirementTypeCount = kSecInvalidRequirementType
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecCSDigestAlgorithm : uint32_t;
typedef enum SecCSDigestAlgorithm SecCSDigestAlgorithm;

enum SecCSDigestAlgorithm : uint32_t {
    kSecCodeSignatureNoHash = 0,
    kSecCodeSignatureHashSHA1 = 1,
    kSecCodeSignatureHashSHA256 = 2,
    kSecCodeSignatureHashSHA256Truncated = 3,
    kSecCodeSignatureHashSHA384 = 4,
    kSecCodeSignatureHashSHA512 = 5
};
#else
typedef uint32_t SecCSDigestAlgorithm;

enum {
    kSecCodeSignatureNoHash = 0,
    kSecCodeSignatureHashSHA1 = 1,
    kSecCodeSignatureHashSHA256 = 2,
    kSecCodeSignatureHashSHA256Truncated = 3,
    kSecCodeSignatureHashSHA384 = 4,
    kSecCodeSignatureHashSHA512 = 5
};
#endif

#ifdef __cplusplus
}
#endif
