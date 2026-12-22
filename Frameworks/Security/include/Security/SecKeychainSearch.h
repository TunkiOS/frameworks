#pragma once
#include <os/availability.h>
#include <Security/SecKeychainItem.h>

#ifdef __cplusplus
extern "C" {
#endif

CFTypeID SecKeychainSearchGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainSearchCreateFromAttributes(CFTypeRef _Nullable keychainOrArray, SecItemClass itemClass, const SecKeychainAttributeList * _Nullable attrList, __attribute__((cf_returns_retained)) SecKeychainSearchRef _Nullable *searchRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecKeychainSearchCopyNext(SecKeychainSearchRef _Nonnull searchRef, __attribute__((cf_returns_retained)) SecKeychainItemRef _Nullable *itemRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
