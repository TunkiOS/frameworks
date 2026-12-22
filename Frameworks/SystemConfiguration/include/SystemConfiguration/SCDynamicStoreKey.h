#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

CFStringRef _Nonnull SCDynamicStoreKeyCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull fmt, ...) __attribute__((format(CFString, 2, 3))) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkGlobalEntity(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain, CFStringRef _Nonnull entity) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkInterface(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkInterfaceEntity(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain, CFStringRef _Nonnull ifname, CFStringRef _Nullable entity) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkServiceEntity(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain, CFStringRef _Nonnull serviceID, CFStringRef _Nullable entity) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nonnull SCDynamicStoreKeyCreateComputerName(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nonnull SCDynamicStoreKeyCreateConsoleUser(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nonnull SCDynamicStoreKeyCreateHostNames(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nonnull SCDynamicStoreKeyCreateLocation(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nonnull SCDynamicStoreKeyCreateProxies(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
