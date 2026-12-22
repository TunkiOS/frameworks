#pragma once
#include <os/availability.h>
#include <LaunchServices/LSConstants.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) LSAcceptanceFlags : OptionBits;
typedef enum LSAcceptanceFlags LSAcceptanceFlags;

enum LSAcceptanceFlags : OptionBits {
    kLSAcceptDefault = 1,
    kLSAcceptAllowLoginUI = 2
};
#else
typedef OptionBits LSAcceptanceFlags;

enum {
    kLSAcceptDefault = 1,
    kLSAcceptAllowLoginUI = 2
};
#endif
extern CFURLRef _Nullable LSCopyDefaultApplicationURLForURL(CFURLRef _Nonnull inURL, LSRolesMask inRoleMask, CFErrorRef _Nullable * _Nullable outError) API_DEPRECATED("No longer supported.", macos(10.10, 100000)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFURLRef _Nullable LSCopyDefaultApplicationURLForContentType(CFStringRef _Nonnull inContentType, LSRolesMask inRoleMask, CFErrorRef _Nullable * _Nullable outError) API_DEPRECATED("No longer supported.", macos(10.10, 100000)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef _Nullable LSCopyApplicationURLsForBundleIdentifier(CFStringRef _Nonnull inBundleIdentifier, CFErrorRef _Nullable * _Nullable outError) API_DEPRECATED("No longer supported.", macos(10.10, 100000)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef _Nullable LSCopyApplicationURLsForURL(CFURLRef _Nonnull inURL, LSRolesMask inRoleMask) API_DEPRECATED("No longer supported.", macos(10.3, 100000)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSCanURLAcceptURL(CFURLRef _Nonnull inItemURL, CFURLRef _Nonnull inTargetURL, LSRolesMask inRoleMask, LSAcceptanceFlags inFlags, Boolean * _Nonnull outAcceptsItem) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSRegisterURL(CFURLRef _Nonnull inURL, Boolean inUpdate) API_AVAILABLE(ios(4.0), macos(10.3), tvos(9.0), watchos(1.0));
extern CFStringRef _Nullable LSCopyDefaultRoleHandlerForContentType(CFStringRef _Nonnull inContentType, LSRolesMask inRole) API_DEPRECATED("No longer supported.", ios(4.0, 100000), macos(10.4, 100000), tvos(9.0, 100000), watchos(1.0, 100000));
extern CFArrayRef _Nullable LSCopyAllRoleHandlersForContentType(CFStringRef _Nonnull inContentType, LSRolesMask inRole) API_DEPRECATED("No longer supported.", macos(10.4, 100000)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSSetDefaultRoleHandlerForContentType(CFStringRef _Nonnull inContentType, LSRolesMask inRole, CFStringRef _Nonnull inHandlerBundleID) API_DEPRECATED("No longer supported.", ios(4.0, 100000), macos(10.4, 100000), tvos(9.0, 100000), watchos(1.0, 100000));
extern CFStringRef _Nullable LSCopyDefaultHandlerForURLScheme(CFStringRef _Nonnull inURLScheme) API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios, watchos, tvos);
extern CFArrayRef _Nullable LSCopyAllHandlersForURLScheme(CFStringRef _Nonnull inURLScheme) API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus LSSetDefaultHandlerForURLScheme(CFStringRef _Nonnull inURLScheme, CFStringRef _Nonnull inHandlerBundleID) API_DEPRECATED("No longer supported.", ios(4.0, 100000), macos(10.4, 100000), tvos(9.0, 100000), watchos(1.0, 100000));

#ifdef __cplusplus
}
#endif

#include <LaunchServices/LSInfoDeprecated.h>
