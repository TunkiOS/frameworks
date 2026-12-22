#pragma once
#include <os/availability.h>
#include <Security/SecItem.h>
#include <CoreFoundation/CoreFoundation.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef _Nonnull kSecSharedPassword API_AVAILABLE(ios(8.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
void SecAddSharedWebCredential(CFStringRef _Nonnull fqdn, CFStringRef _Nonnull account, CFStringRef _Nullable password, void (^ _Nonnull completionHandler)(CFErrorRef _Nullable)) API_DEPRECATED("No longer supported.", ios(8.0, 26.2), macCatalyst(14.0, 26.2), macos(11.0, 26.2)) API_UNAVAILABLE(tvos, watchos);
void SecRequestSharedWebCredential(CFStringRef _Nullable fqdn, CFStringRef _Nullable account, void (^ _Nonnull completionHandler)(CFArrayRef _Nullable, CFErrorRef _Nullable)) API_DEPRECATED("No longer supported.", ios(8.0, 14.0), macCatalyst(14.0, 14.0), macos(11.0, 11.0)) API_UNAVAILABLE(tvos, watchos);
CFStringRef _Nullable SecCreateSharedWebCredentialPassword(void) API_AVAILABLE(ios(8.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);

#ifdef __cplusplus
}
#endif
