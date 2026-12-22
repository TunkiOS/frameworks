#pragma once
#include <os/availability.h>
#include <Security/CSCommon.h>

#ifdef __cplusplus
extern "C" {
#endif

CFTypeID SecStaticCodeGetTypeID(void);
OSStatus SecStaticCodeCreateWithPath(CFURLRef _Nonnull path, SecCSFlags flags, __attribute__((cf_returns_retained)) SecStaticCodeRef _Nullable *staticCode);
extern const CFStringRef _Nonnull kSecCodeAttributeArchitecture;
extern const CFStringRef _Nonnull kSecCodeAttributeSubarchitecture;
extern const CFStringRef _Nonnull kSecCodeAttributeUniversalFileOffset;
extern const CFStringRef _Nonnull kSecCodeAttributeBundleVersion;
OSStatus SecStaticCodeCreateWithPathAndAttributes(CFURLRef _Nonnull path, SecCSFlags flags, CFDictionaryRef _Nonnull attributes, __attribute__((cf_returns_retained)) SecStaticCodeRef _Nullable *staticCode);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : uint32_t {
    kSecCSCheckAllArchitectures = 1 << 0,
    kSecCSDoNotValidateExecutable = 1 << 1,
    kSecCSDoNotValidateResources = 1 << 2,
    kSecCSBasicValidateOnly = kSecCSDoNotValidateExecutable | kSecCSDoNotValidateResources,
    kSecCSCheckNestedCode = 1 << 3,
    kSecCSStrictValidate = 1 << 4,
    kSecCSFullReport = 1 << 5,
    kSecCSCheckGatekeeperArchitectures = (1 << 6) | kSecCSCheckAllArchitectures,
    kSecCSRestrictSymlinks = 1 << 7,
    kSecCSRestrictToAppLike = 1 << 8,
    kSecCSRestrictSidebandData = 1 << 9,
    kSecCSUseSoftwareSigningCert = 1 << 10,
    kSecCSValidatePEH = 1 << 11,
    kSecCSSingleThreaded = 1 << 12,
    kSecCSAllowNetworkAccess API_AVAILABLE(macos(11.3)) = 1 << 16,
    kSecCSFastExecutableValidation API_AVAILABLE(macos(11.3)) = 1 << 17
};
#else

enum {
    kSecCSCheckAllArchitectures = 1 << 0,
    kSecCSDoNotValidateExecutable = 1 << 1,
    kSecCSDoNotValidateResources = 1 << 2,
    kSecCSBasicValidateOnly = kSecCSDoNotValidateExecutable | kSecCSDoNotValidateResources,
    kSecCSCheckNestedCode = 1 << 3,
    kSecCSStrictValidate = 1 << 4,
    kSecCSFullReport = 1 << 5,
    kSecCSCheckGatekeeperArchitectures = (1 << 6) | kSecCSCheckAllArchitectures,
    kSecCSRestrictSymlinks = 1 << 7,
    kSecCSRestrictToAppLike = 1 << 8,
    kSecCSRestrictSidebandData = 1 << 9,
    kSecCSUseSoftwareSigningCert = 1 << 10,
    kSecCSValidatePEH = 1 << 11,
    kSecCSSingleThreaded = 1 << 12,
    kSecCSAllowNetworkAccess API_AVAILABLE(macos(11.3)) = 1 << 16,
    kSecCSFastExecutableValidation API_AVAILABLE(macos(11.3)) = 1 << 17
};
#endif
OSStatus SecStaticCodeCheckValidity(SecStaticCodeRef _Nonnull staticCode, SecCSFlags flags, SecRequirementRef _Nullable requirement);
OSStatus SecStaticCodeCheckValidityWithErrors(SecStaticCodeRef _Nonnull staticCode, SecCSFlags flags, SecRequirementRef _Nullable requirement, CFErrorRef _Nullable * _Nullable errors);

#ifdef __cplusplus
}
#endif
