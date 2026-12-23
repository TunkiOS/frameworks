#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecKeychainItem.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The Core Foundation type of searches for items.
CFTypeID SecKeychainSearchGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Makes a search for items of a class with some attributes.
OSStatus SecKeychainSearchCreateFromAttributes(CFTypeRef _Nullable keychainOrArray, SecItemClass itemClass, const SecKeychainAttributeList * _Nullable attrList, __attribute__((cf_returns_retained)) SecKeychainSearchRef _Nullable *searchRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Gives the next item, or errSecItemNotFound after the last.
OSStatus SecKeychainSearchCopyNext(SecKeychainSearchRef _Nonnull searchRef, __attribute__((cf_returns_retained)) SecKeychainItemRef _Nullable *itemRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
