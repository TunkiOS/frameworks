#pragma once
#include <os/availability.h>
#include <Security/CSCommon.h>
#include <Security/SecCertificate.h>

#ifdef __cplusplus
extern "C" {
#endif

CFTypeID SecRequirementGetTypeID(void);
OSStatus SecRequirementCreateWithData(CFDataRef _Nonnull data, SecCSFlags flags, __attribute__((cf_returns_retained)) SecRequirementRef _Nullable *requirement);
OSStatus SecRequirementCreateWithString(CFStringRef _Nonnull text, SecCSFlags flags, __attribute__((cf_returns_retained)) SecRequirementRef _Nullable *requirement);
OSStatus SecRequirementCreateWithStringAndErrors(CFStringRef _Nonnull text, SecCSFlags flags, CFErrorRef _Nullable * _Nullable errors, __attribute__((cf_returns_retained)) SecRequirementRef _Nullable *requirement);
OSStatus SecRequirementCopyData(SecRequirementRef _Nonnull requirement, SecCSFlags flags, __attribute__((cf_returns_retained)) CFDataRef _Nullable *data);
OSStatus SecRequirementCopyString(SecRequirementRef _Nonnull requirement, SecCSFlags flags, __attribute__((cf_returns_retained)) CFStringRef _Nullable *text);

#ifdef __cplusplus
}
#endif
