#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecTransform.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef kSecDigestMD2 API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecDigestMD4 API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecDigestMD5 API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecDigestSHA1 API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecDigestSHA2 API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecDigestHMACMD5 API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecDigestHMACSHA1 API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecDigestHMACSHA2 API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecDigestTypeAttribute API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecDigestLengthAttribute API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecDigestHMACKeyAttribute API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
SecTransformRef _Nonnull SecDigestTransformCreate(CFTypeRef _Nullable digestType, CFIndex digestLength, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
CFTypeID SecDigestTransformGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
