#pragma once
#include <os/availability.h>
#include <Security/CSCommon.h>
#include <CoreFoundation/CFBase.h>
#include <xpc/xpc.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The Core Foundation type of code that runs.
CFTypeID SecCodeGetTypeID(void);
/// Gives the code of the program itself.
OSStatus SecCodeCopySelf(SecCSFlags flags, __attribute__((cf_returns_retained)) SecCodeRef _Nullable *self);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : uint32_t {
    kSecCSUseAllArchitectures = 1 << 0
};
#else

enum {
    kSecCSUseAllArchitectures = 1 << 0
};
#endif
/// Gives the files of code that runs.
OSStatus SecCodeCopyStaticCode(SecCodeRef _Nonnull code, SecCSFlags flags, __attribute__((cf_returns_retained)) SecStaticCodeRef _Nullable *staticCode);
OSStatus SecCodeCopyHost(SecCodeRef _Nonnull guest, SecCSFlags flags, __attribute__((cf_returns_retained)) SecCodeRef _Nullable *host);
extern const CFStringRef _Nonnull kSecGuestAttributeCanonical;
extern const CFStringRef _Nonnull kSecGuestAttributeHash;
extern const CFStringRef _Nonnull kSecGuestAttributeMachPort;
extern const CFStringRef _Nonnull kSecGuestAttributePid;
extern const CFStringRef _Nonnull kSecGuestAttributeAudit;
extern const CFStringRef _Nonnull kSecGuestAttributeDynamicCode;
extern const CFStringRef _Nonnull kSecGuestAttributeDynamicCodeInfoPlist;
extern const CFStringRef _Nonnull kSecGuestAttributeArchitecture;
extern const CFStringRef _Nonnull kSecGuestAttributeSubarchitecture;
/// Fails, as other programs aren't looked for.
OSStatus SecCodeCopyGuestWithAttributes(SecCodeRef _Nullable host, CFDictionaryRef _Nullable attributes, SecCSFlags flags, __attribute__((cf_returns_retained)) SecCodeRef _Nullable *guest);
OSStatus SecCodeCreateWithXPCMessage(xpc_object_t _Nonnull message, SecCSFlags flags, __attribute__((cf_returns_retained)) SecCodeRef _Nullable *target);
/// Fails with errSecCSUnimplemented: signatures of code aren't checked, and never said to be valid.
OSStatus SecCodeCheckValidity(SecCodeRef _Nonnull code, SecCSFlags flags, SecRequirementRef _Nullable requirement);
/// Does what SecCodeCheckValidity does, and gives the failure as an error too.
OSStatus SecCodeCheckValidityWithErrors(SecCodeRef _Nonnull code, SecCSFlags flags, SecRequirementRef _Nullable requirement, CFErrorRef _Nullable * _Nullable errors);
OSStatus SecCodeValidateFileResource(SecStaticCodeRef _Nonnull code, CFStringRef _Nonnull relativePath, CFDataRef _Nonnull fileData, SecCSFlags flags) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
/// Gives where code is: the bundle, or the file if there is none.
OSStatus SecCodeCopyPath(SecStaticCodeRef _Nonnull staticCode, SecCSFlags flags, __attribute__((cf_returns_retained)) CFURLRef _Nullable *path);
/// Fails, as signatures of code aren't read.
OSStatus SecCodeCopyDesignatedRequirement(SecStaticCodeRef _Nonnull code, SecCSFlags flags, __attribute__((cf_returns_retained)) SecRequirementRef _Nullable *requirement);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : uint32_t {
    kSecCSInternalInformation = 1 << 0,
    kSecCSSigningInformation = 1 << 1,
    kSecCSRequirementInformation = 1 << 2,
    kSecCSDynamicInformation = 1 << 3,
    kSecCSContentInformation = 1 << 4,
    kSecCSSkipResourceDirectory = 1 << 5,
    kSecCSCalculateCMSDigest = 1 << 6
};
#else

enum {
    kSecCSInternalInformation = 1 << 0,
    kSecCSSigningInformation = 1 << 1,
    kSecCSRequirementInformation = 1 << 2,
    kSecCSDynamicInformation = 1 << 3,
    kSecCSContentInformation = 1 << 4,
    kSecCSSkipResourceDirectory = 1 << 5,
    kSecCSCalculateCMSDigest = 1 << 6
};
#endif
extern const CFStringRef _Nonnull kSecCodeInfoCertificates;
extern const CFStringRef _Nonnull kSecCodeInfoChangedFiles;
extern const CFStringRef _Nonnull kSecCodeInfoCMS;
extern const CFStringRef _Nonnull kSecCodeInfoTotalSignatures;
extern const CFStringRef _Nonnull kSecCodeInfoChosenSignature;
extern const CFStringRef _Nonnull kSecCodeInfoDesignatedRequirement;
extern const CFStringRef _Nonnull kSecCodeInfoEntitlements;
extern const CFStringRef _Nonnull kSecCodeInfoEntitlementsDict;
extern const CFStringRef _Nonnull kSecCodeInfoFlags;
extern const CFStringRef _Nonnull kSecCodeInfoFormat;
extern const CFStringRef _Nonnull kSecCodeInfoDigestAlgorithm;
extern const CFStringRef _Nonnull kSecCodeInfoDigestAlgorithms;
extern const CFStringRef _Nonnull kSecCodeInfoPlatformIdentifier;
extern const CFStringRef _Nonnull kSecCodeInfoIdentifier;
extern const CFStringRef _Nonnull kSecCodeInfoImplicitDesignatedRequirement;
extern const CFStringRef _Nonnull kSecCodeInfoDefaultDesignatedLightweightCodeRequirement;
extern const CFStringRef _Nonnull kSecCodeInfoMainExecutable;
extern const CFStringRef _Nonnull kSecCodeInfoPList;
extern const CFStringRef _Nonnull kSecCodeInfoRequirements;
extern const CFStringRef _Nonnull kSecCodeInfoRequirementData;
extern const CFStringRef _Nonnull kSecCodeInfoSource;
extern const CFStringRef _Nonnull kSecCodeInfoStatus;
extern const CFStringRef _Nonnull kSecCodeInfoTeamIdentifier;
extern const CFStringRef _Nonnull kSecCodeInfoTime;
extern const CFStringRef _Nonnull kSecCodeInfoTimestamp;
extern const CFStringRef _Nonnull kSecCodeInfoTrust;
extern const CFStringRef _Nonnull kSecCodeInfoUnique;
extern const CFStringRef _Nonnull kSecCodeInfoCdHashes;
extern const CFStringRef _Nonnull kSecCodeInfoRuntimeVersion;
extern const CFStringRef _Nonnull kSecCodeInfoStapledNotarizationTicket;
extern const CFStringRef _Nonnull kSecCodeInfoSignerInfoSKID;
/// Fails, as signatures of code aren't read.
OSStatus SecCodeCopySigningInformation(SecStaticCodeRef _Nonnull code, SecCSFlags flags, __attribute__((cf_returns_retained)) CFDictionaryRef _Nullable *information);
OSStatus SecCodeMapMemory(SecStaticCodeRef _Nonnull code, SecCSFlags flags);

#ifdef __cplusplus
}
#endif
