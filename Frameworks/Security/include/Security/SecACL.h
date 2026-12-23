#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecBase.h>
#include <Security/cssmtype.h>
#include <Security/cssmapple.h>
#include <Security/SecAccess.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecKeychainPromptSelector : uint16;
typedef enum SecKeychainPromptSelector SecKeychainPromptSelector;

enum SecKeychainPromptSelector : uint16 {
    kSecKeychainPromptRequirePassphase = 1,
    kSecKeychainPromptUnsigned = 16,
    kSecKeychainPromptUnsignedAct = 32,
    kSecKeychainPromptInvalid = 64,
    kSecKeychainPromptInvalidAct = 128
};
#else
typedef uint16 SecKeychainPromptSelector;

enum {
    kSecKeychainPromptRequirePassphase = 1,
    kSecKeychainPromptUnsigned = 16,
    kSecKeychainPromptUnsignedAct = 32,
    kSecKeychainPromptInvalid = 64,
    kSecKeychainPromptInvalidAct = 128
};
#endif
CFTypeID SecACLGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.3, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecACLCreateFromSimpleContents(SecAccessRef _Nonnull access, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, const CSSM_ACL_KEYCHAIN_PROMPT_SELECTOR * _Nonnull promptSelector, __attribute__((cf_returns_retained)) SecACLRef _Nullable *newAcl) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecACLCreateWithSimpleContents(SecAccessRef _Nonnull access, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, SecKeychainPromptSelector promptSelector, __attribute__((cf_returns_retained)) SecACLRef _Nullable *newAcl) API_DEPRECATED("No longer supported.", macos(10.7, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecACLRemove(SecACLRef _Nonnull aclRef) API_DEPRECATED("No longer supported.", macos(10.3, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecACLCopySimpleContents(SecACLRef _Nonnull acl, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *applicationList, __attribute__((cf_returns_retained)) CFStringRef _Nullable *description, CSSM_ACL_KEYCHAIN_PROMPT_SELECTOR * _Nonnull promptSelector) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecACLCopyContents(SecACLRef _Nonnull acl, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *applicationList, __attribute__((cf_returns_retained)) CFStringRef _Nullable *description, SecKeychainPromptSelector * _Nonnull promptSelector) API_DEPRECATED("No longer supported.", macos(10.7, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecACLSetSimpleContents(SecACLRef _Nonnull acl, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, const CSSM_ACL_KEYCHAIN_PROMPT_SELECTOR * _Nonnull promptSelector) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecACLSetContents(SecACLRef _Nonnull acl, CFArrayRef _Nullable applicationList, CFStringRef _Nonnull description, SecKeychainPromptSelector promptSelector) API_DEPRECATED("No longer supported.", macos(10.7, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecACLGetAuthorizations(SecACLRef _Nonnull acl, CSSM_ACL_AUTHORIZATION_TAG * _Nonnull tags, uint32 * _Nonnull tagCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
CFArrayRef _Nonnull SecACLCopyAuthorizations(SecACLRef _Nonnull acl) API_DEPRECATED("No longer supported.", macos(10.7, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecACLSetAuthorizations(SecACLRef _Nonnull acl, CSSM_ACL_AUTHORIZATION_TAG * _Nonnull tags, uint32 tagCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecACLUpdateAuthorizations(SecACLRef _Nonnull acl, CFArrayRef _Nonnull authorizations) API_DEPRECATED("No longer supported.", macos(10.7, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
