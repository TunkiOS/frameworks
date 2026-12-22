#pragma once
#include <os/availability.h>
#include <Security/SecBase.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

CFTypeID SecTrustedApplicationGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecTrustedApplicationCreateFromPath(const char * _Nullable path, __attribute__((cf_returns_retained)) SecTrustedApplicationRef _Nullable *app) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecTrustedApplicationCopyData(SecTrustedApplicationRef _Nonnull appRef, __attribute__((cf_returns_retained)) CFDataRef _Nullable *data) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
OSStatus SecTrustedApplicationSetData(SecTrustedApplicationRef _Nonnull appRef, CFDataRef _Nonnull data) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
