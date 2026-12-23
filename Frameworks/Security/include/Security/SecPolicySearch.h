#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecBase.h>
#include <Security/cssmtype.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) OpaquePolicySearchRef;
typedef struct OpaquePolicySearchRef *SecPolicySearchRef;
/// The Core Foundation type of searches for policies.
CFTypeID SecPolicySearchGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Makes a search for policies.
OSStatus SecPolicySearchCreate(CSSM_CERT_TYPE certType, const SecAsn1Oid * _Nonnull policyOID, const SecAsn1Item * _Nullable value, __attribute__((cf_returns_retained)) SecPolicySearchRef _Nullable *searchRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Gives the next policy, or an error after the last.
OSStatus SecPolicySearchCopyNext(SecPolicySearchRef _Nonnull searchRef, __attribute__((cf_returns_retained)) SecPolicyRef _Nullable *policyRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
