#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Makes a key from a format and what goes into it.
CFStringRef _Nonnull SCDynamicStoreKeyCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull fmt, ...) __attribute__((format(CFString, 2, 3))) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The key of something about the network as a whole, such as the default route.
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkGlobalEntity(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain, CFStringRef _Nonnull entity) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The key of the list of all interfaces.
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkInterface(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The key of something about one interface, or of the interface itself if no entity is named.
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkInterfaceEntity(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain, CFStringRef _Nonnull ifname, CFStringRef _Nullable entity) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The key of something about one service, or of the service itself if no entity is named.
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkServiceEntity(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain, CFStringRef _Nonnull serviceID, CFStringRef _Nullable entity) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The key that has the computer's name.
CFStringRef _Nonnull SCDynamicStoreKeyCreateComputerName(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The key that has the user who sits at the machine.
CFStringRef _Nonnull SCDynamicStoreKeyCreateConsoleUser(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The key that has the machine's name on its local network.
CFStringRef _Nonnull SCDynamicStoreKeyCreateHostNames(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
/// The key that has the network location in use.
CFStringRef _Nonnull SCDynamicStoreKeyCreateLocation(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
/// The key that has the proxies.
CFStringRef _Nonnull SCDynamicStoreKeyCreateProxies(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
