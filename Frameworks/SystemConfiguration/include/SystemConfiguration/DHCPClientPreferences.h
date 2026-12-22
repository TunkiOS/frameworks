#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CFString.h>

#ifdef __cplusplus
extern "C" {
#endif

Boolean DHCPClientPreferencesSetApplicationOptions(CFStringRef _Nonnull applicationID, const UInt8 * _Nullable options, CFIndex count) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
UInt8 * _Nullable DHCPClientPreferencesCopyApplicationOptions(CFStringRef _Nonnull applicationID, CFIndex * _Nonnull count) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
