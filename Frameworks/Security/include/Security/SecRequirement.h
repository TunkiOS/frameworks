#pragma once
#include <os/availability.h>
#include <Security/CSCommon.h>
#include <Security/SecCertificate.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The Core Foundation type of requirements.
CFTypeID SecRequirementGetTypeID(void);
/// Makes a requirement from its compiled form.
OSStatus SecRequirementCreateWithData(CFDataRef _Nonnull data, SecCSFlags flags, __attribute__((cf_returns_retained)) SecRequirementRef _Nullable *requirement);
/// Makes a requirement from text.
OSStatus SecRequirementCreateWithString(CFStringRef _Nonnull text, SecCSFlags flags, __attribute__((cf_returns_retained)) SecRequirementRef _Nullable *requirement);
/// Makes a requirement from text, and gives an error if the text isn't one.
OSStatus SecRequirementCreateWithStringAndErrors(CFStringRef _Nonnull text, SecCSFlags flags, CFErrorRef _Nullable * _Nullable errors, __attribute__((cf_returns_retained)) SecRequirementRef _Nullable *requirement);
/// Gives a requirement in its compiled form.
OSStatus SecRequirementCopyData(SecRequirementRef _Nonnull requirement, SecCSFlags flags, __attribute__((cf_returns_retained)) CFDataRef _Nullable *data);
/// Gives a requirement as text.
OSStatus SecRequirementCopyString(SecRequirementRef _Nonnull requirement, SecCSFlags flags, __attribute__((cf_returns_retained)) CFStringRef _Nullable *text);

#ifdef __cplusplus
}
#endif
