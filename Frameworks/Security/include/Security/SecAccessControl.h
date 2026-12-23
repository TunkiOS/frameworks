#pragma once
#include <os/availability.h>
#include <Security/SecBase.h>
#include <CoreFoundation/CFError.h>
#include <sys/cdefs.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The Core Foundation type of such rules.
CFTypeID SecAccessControlGetTypeID(void) API_AVAILABLE(macos(10.10));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SecAccessControlCreateFlags : CFOptionFlags;
typedef enum SecAccessControlCreateFlags SecAccessControlCreateFlags;

enum API_AVAILABLE(macos(10.10)) SecAccessControlCreateFlags : CFOptionFlags {
    /// The user has to show that they are there, in any way.
    kSecAccessControlUserPresence = 1U << 0,
    /// A finger or face that is known at the time of use.
    kSecAccessControlBiometryAny API_AVAILABLE(macos(10.13.4), ios(11.3)) = 1U << 1,
    /// The older name of kSecAccessControlBiometryAny.
    kSecAccessControlTouchIDAny API_DEPRECATED("No longer supported.", macos(10.12.1, 10.13.4), ios(9.0, 11.3)) = 1U << 1,
    /// A finger or face that was known when the item was made.
    kSecAccessControlBiometryCurrentSet API_AVAILABLE(macos(10.13.4), ios(11.3)) = 1U << 3,
    /// The older name of kSecAccessControlBiometryCurrentSet.
    kSecAccessControlTouchIDCurrentSet API_DEPRECATED("No longer supported.", macos(10.12.1, 10.13.4), ios(9.0, 11.3)) = 1U << 3,
    /// The passcode of the device.
    kSecAccessControlDevicePasscode API_AVAILABLE(macos(10.11), ios(9.0)) = 1U << 4,
    /// A watch that is near.
    kSecAccessControlWatch API_DEPRECATED("No longer supported.", macos(10.15, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(ios) = 1U << 5,
    /// Another device of the user's that is near.
    kSecAccessControlCompanion API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0)) = 1U << 5,
    /// One of the conditions is enough.
    kSecAccessControlOr API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 14,
    /// All conditions are needed.
    kSecAccessControlAnd API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 15,
    /// The private key can be used to sign.
    kSecAccessControlPrivateKeyUsage API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 30,
    /// A password that the program gives.
    kSecAccessControlApplicationPassword API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 31
};
#else
typedef CFOptionFlags SecAccessControlCreateFlags;

enum API_AVAILABLE(macos(10.10)) {
    /// The user has to show that they are there, in any way.
    kSecAccessControlUserPresence = 1U << 0,
    /// A finger or face that is known at the time of use.
    kSecAccessControlBiometryAny API_AVAILABLE(macos(10.13.4), ios(11.3)) = 1U << 1,
    /// The older name of kSecAccessControlBiometryAny.
    kSecAccessControlTouchIDAny API_DEPRECATED("No longer supported.", macos(10.12.1, 10.13.4), ios(9.0, 11.3)) = 1U << 1,
    /// A finger or face that was known when the item was made.
    kSecAccessControlBiometryCurrentSet API_AVAILABLE(macos(10.13.4), ios(11.3)) = 1U << 3,
    /// The older name of kSecAccessControlBiometryCurrentSet.
    kSecAccessControlTouchIDCurrentSet API_DEPRECATED("No longer supported.", macos(10.12.1, 10.13.4), ios(9.0, 11.3)) = 1U << 3,
    /// The passcode of the device.
    kSecAccessControlDevicePasscode API_AVAILABLE(macos(10.11), ios(9.0)) = 1U << 4,
    /// A watch that is near.
    kSecAccessControlWatch API_DEPRECATED("No longer supported.", macos(10.15, 15.0), macCatalyst(13.0, 18.0)) API_UNAVAILABLE(ios) = 1U << 5,
    /// Another device of the user's that is near.
    kSecAccessControlCompanion API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0)) = 1U << 5,
    /// One of the conditions is enough.
    kSecAccessControlOr API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 14,
    /// All conditions are needed.
    kSecAccessControlAnd API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 15,
    /// The private key can be used to sign.
    kSecAccessControlPrivateKeyUsage API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 30,
    /// A password that the program gives.
    kSecAccessControlApplicationPassword API_AVAILABLE(macos(10.12.1), ios(9.0)) = 1U << 31
};
#endif
/// Makes a rule for when an item can be used: what protects it, and what the user has to do.
SecAccessControlRef _Nullable SecAccessControlCreateWithFlags(CFAllocatorRef _Nullable allocator, CFTypeRef _Nonnull protection, SecAccessControlCreateFlags flags, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.10), ios(8.0));

#ifdef __cplusplus
}
#endif
