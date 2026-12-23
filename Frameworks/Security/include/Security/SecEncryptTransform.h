#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>

#define __SEC_ENCRYPT_TRANSFORM__ 1

#include <CoreFoundation/CoreFoundation.h>
#include <Security/SecKey.h>
#include <Security/SecTransform.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef kSecPaddingNoneKey API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecPaddingPKCS1Key API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecPaddingPKCS5Key API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecPaddingPKCS7Key API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecPaddingOAEPKey API_DEPRECATED("No longer supported.", macos(10.8, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecModeNoneKey API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecModeECBKey API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecModeCBCKey API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecModeCFBKey API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecModeOFBKey API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecEncryptKey API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecPaddingKey API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecIVKey API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecEncryptionMode API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecOAEPMessageLengthAttributeName API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecOAEPEncodingParametersAttributeName API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecOAEPMGF1DigestAlgorithmAttributeName API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
SecTransformRef _Nonnull SecEncryptTransformCreate(SecKeyRef _Nonnull keyRef, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
SecTransformRef _Nonnull SecDecryptTransformCreate(SecKeyRef _Nonnull keyRef, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
CFTypeID SecDecryptTransformGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
CFTypeID SecEncryptTransformGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
