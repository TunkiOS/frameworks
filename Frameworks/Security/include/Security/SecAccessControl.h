#pragma once
#include <os/availability.h>
#include <Security/SecBase.h>
#include <CoreFoundation/CFError.h>
#include <sys/cdefs.h>

#ifdef __cplusplus
extern "C" {
#endif

CFTypeID SecAccessControlGetTypeID(void) API_AVAILABLE(macos(10.10));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecAccessControlCreateFlags : CFOptionFlags;
typedef enum SecAccessControlCreateFlags SecAccessControlCreateFlags;

enum API_AVAILABLE(macos(10.10)) SecAccessControlCreateFlags : CFOptionFlags {
    kSecAccessControlUserPresence = 1U << 0,
    kSecAccessControlBiometryAny API_AVAILABLE(macos(10.13.4), ios(11.3)) = 1U << 1,
    kSecAccessControlTouchIDAny API_DEPRECATED("No longer supported.", macos(10.12.1, 10.13.4), ios(9.0, 11.3)) = 1U << 1,
    kSecAccessControlBiometryCurrentSet API_AVAILABLE(macos(10.13.4), ios(11.3)) = 1U << 3,
    kSecAccessControlTouchIDCurrentSet API_DEPRECATED("No longer supported.", macos(10.12.1, 10.13.4), ios(9.0, 11.3)) = 1U << 3,
    kSecAccessControlDevicePasscode API_AVAILABLE(macos(10.11), ios(9.0)) = 1U << 4,
    kSecAccessControlWatch API_DEPRECATED("No longer supported.", macos(10.15, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(ios) = 1U << 5,
    kSecAccessControlCompanion API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0)) = 1U << 5,
    kSecAccessControlOr API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 14,
    kSecAccessControlAnd API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 15,
    kSecAccessControlPrivateKeyUsage API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 30,
    kSecAccessControlApplicationPassword API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 31
};
#else
typedef CFOptionFlags SecAccessControlCreateFlags;

enum API_AVAILABLE(macos(10.10)) {
    kSecAccessControlUserPresence = 1U << 0,
    kSecAccessControlBiometryAny API_AVAILABLE(macos(10.13.4), ios(11.3)) = 1U << 1,
    kSecAccessControlTouchIDAny API_DEPRECATED("No longer supported.", macos(10.12.1, 10.13.4), ios(9.0, 11.3)) = 1U << 1,
    kSecAccessControlBiometryCurrentSet API_AVAILABLE(macos(10.13.4), ios(11.3)) = 1U << 3,
    kSecAccessControlTouchIDCurrentSet API_DEPRECATED("No longer supported.", macos(10.12.1, 10.13.4), ios(9.0, 11.3)) = 1U << 3,
    kSecAccessControlDevicePasscode API_AVAILABLE(macos(10.11), ios(9.0)) = 1U << 4,
    kSecAccessControlWatch API_DEPRECATED("No longer supported.", macos(10.15, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(ios) = 1U << 5,
    kSecAccessControlCompanion API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0)) = 1U << 5,
    kSecAccessControlOr API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 14,
    kSecAccessControlAnd API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 15,
    kSecAccessControlPrivateKeyUsage API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 30,
    kSecAccessControlApplicationPassword API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 31
};
#endif
SecAccessControlRef _Nullable SecAccessControlCreateWithFlags(CFAllocatorRef _Nullable allocator, CFTypeRef _Nonnull protection, SecAccessControlCreateFlags flags, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.10), ios(8.0));

#ifdef __cplusplus
}
#endif
