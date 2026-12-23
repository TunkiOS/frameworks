#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecTransform.h>
#include <Security/SecBase.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef _Nonnull kSecKeyAttributeName;
extern CFStringRef _Nonnull const kSecSignatureAttributeName;
extern const CFStringRef kSecInputIsAttributeName API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef _Nonnull kSecInputIsPlainText;
extern CFStringRef _Nonnull const kSecInputIsDigest;
extern const CFStringRef kSecInputIsRaw API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
SecTransformRef _Nullable SecSignTransformCreate(SecKeyRef _Nonnull key, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
SecTransformRef _Nullable SecVerifyTransformCreate(SecKeyRef _Nonnull key, CFDataRef _Nullable signature, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
