#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecBase.h>
#include <Security/cssmtype.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFString.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) OpaqueSecIdentitySearchRef;
typedef struct OpaqueSecIdentitySearchRef *SecIdentitySearchRef;
/// The Core Foundation type of searches for identities.
CFTypeID SecIdentitySearchGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Makes a search for the identities in the keychain.
OSStatus SecIdentitySearchCreate(CFTypeRef _Nullable keychainOrArray, CSSM_KEYUSE keyUsage, __attribute__((cf_returns_retained)) SecIdentitySearchRef _Nullable *searchRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Gives the next identity, or errSecItemNotFound after the last.
OSStatus SecIdentitySearchCopyNext(SecIdentitySearchRef _Nonnull searchRef, __attribute__((cf_returns_retained)) SecIdentityRef _Nullable *identity) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
