#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecBase.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The Core Foundation type of such objects.
CFTypeID SecTrustedApplicationGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Makes an object for the program at a path, or for this one if that is NULL.
OSStatus SecTrustedApplicationCreateFromPath(const char * _Nullable path, __attribute__((cf_returns_retained)) SecTrustedApplicationRef _Nullable *app) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Gives the data that stands for a program: its path with a zero at the end.
OSStatus SecTrustedApplicationCopyData(SecTrustedApplicationRef _Nonnull appRef, __attribute__((cf_returns_retained)) CFDataRef _Nullable *data) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);
/// Sets the data that stands for a program.
OSStatus SecTrustedApplicationSetData(SecTrustedApplicationRef _Nonnull appRef, CFDataRef _Nonnull data) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif
