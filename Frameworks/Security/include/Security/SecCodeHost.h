#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/CSCommon.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : uint32_t {
    kSecCSDedicatedHost = 1 << 0,
    kSecCSGenerateGuestHash = 1 << 1
};
#else

enum {
    kSecCSDedicatedHost = 1 << 0,
    kSecCSGenerateGuestHash = 1 << 1
};
#endif
OSStatus SecHostCreateGuest(SecGuestRef host, uint32_t status, CFURLRef _Nonnull path, CFDictionaryRef _Nullable attributes, SecCSFlags flags, SecGuestRef * _Nonnull newGuest) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
OSStatus SecHostRemoveGuest(SecGuestRef host, SecGuestRef guest, SecCSFlags flags) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
OSStatus SecHostSelectGuest(SecGuestRef guestRef, SecCSFlags flags) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
OSStatus SecHostSelectedGuest(SecCSFlags flags, SecGuestRef * _Nonnull guestRef) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
OSStatus SecHostSetGuestStatus(SecGuestRef guestRef, uint32_t status, CFDictionaryRef _Nullable attributes, SecCSFlags flags) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
OSStatus SecHostSetHostingPort(mach_port_t hostingPort, SecCSFlags flags) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));

#ifdef __cplusplus
}
#endif
#endif
