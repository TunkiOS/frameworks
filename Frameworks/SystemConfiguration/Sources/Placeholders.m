// Placeholder bodies for what SystemConfiguration declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SystemConfiguration/SystemConfiguration.h>
#import <SystemConfiguration/CaptiveNetwork.h>
#import <SystemConfiguration/DHCPClientPreferences.h>
#import <SystemConfiguration/SCDynamicStore.h>
#import <SystemConfiguration/SCDynamicStoreCopyDHCPInfo.h>
#import <SystemConfiguration/SCDynamicStoreCopySpecific.h>
#import <SystemConfiguration/SCDynamicStoreKey.h>
#import <SystemConfiguration/SCNetwork.h>
#import <SystemConfiguration/SCNetworkConfiguration.h>
#import <SystemConfiguration/SCNetworkConnection.h>
#import <SystemConfiguration/SCNetworkReachability.h>
#import <SystemConfiguration/SCPreferences.h>
#import <SystemConfiguration/SCPreferencesPath.h>
#import <SystemConfiguration/SCPreferencesSetSpecific.h>
#import <SystemConfiguration/SCSchemaDefinitions.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SystemConfiguration: %s is not implemented\n", name);
    abort();
}

Boolean CNMarkPortalOffline(CFStringRef _Nonnull interfaceName) { Stop(__func__); }
Boolean CNMarkPortalOnline(CFStringRef _Nonnull interfaceName) { Stop(__func__); }
Boolean CNSetSupportedSSIDs(CFArrayRef _Nonnull ssidArray) { Stop(__func__); }
UInt8 * _Nullable DHCPClientPreferencesCopyApplicationOptions(CFStringRef _Nonnull applicationID, CFIndex * _Nonnull count) { Stop(__func__); }
Boolean DHCPClientPreferencesSetApplicationOptions(CFStringRef _Nonnull applicationID, const UInt8 * _Nullable options, CFIndex count) { Stop(__func__); }
CFArrayRef _Nonnull SCBondInterfaceCopyAll(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
CFArrayRef _Nonnull SCBondInterfaceCopyAvailableMemberInterfaces(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
SCBondStatusRef _Nullable SCBondInterfaceCopyStatus(SCBondInterfaceRef _Nonnull bond) { Stop(__func__); }
SCBondInterfaceRef _Nullable SCBondInterfaceCreate(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
CFArrayRef _Nullable SCBondInterfaceGetMemberInterfaces(SCBondInterfaceRef _Nonnull bond) { Stop(__func__); }
CFDictionaryRef _Nullable SCBondInterfaceGetOptions(SCBondInterfaceRef _Nonnull bond) { Stop(__func__); }
Boolean SCBondInterfaceRemove(SCBondInterfaceRef _Nonnull bond) { Stop(__func__); }
Boolean SCBondInterfaceSetLocalizedDisplayName(SCBondInterfaceRef _Nonnull bond, CFStringRef _Nonnull newName) { Stop(__func__); }
Boolean SCBondInterfaceSetMemberInterfaces(SCBondInterfaceRef _Nonnull bond, CFArrayRef _Nonnull members) { Stop(__func__); }
Boolean SCBondInterfaceSetOptions(SCBondInterfaceRef _Nonnull bond, CFDictionaryRef _Nonnull newOptions) { Stop(__func__); }
CFDictionaryRef _Nullable SCBondStatusGetInterfaceStatus(SCBondStatusRef _Nonnull bondStatus, SCNetworkInterfaceRef _Nullable interface) { Stop(__func__); }
CFArrayRef _Nullable SCBondStatusGetMemberInterfaces(SCBondStatusRef _Nonnull bondStatus) { Stop(__func__); }
CFTypeID SCBondStatusGetTypeID(void) { Stop(__func__); }
CFDictionaryRef _Nullable SCNetworkConnectionCopyExtendedStatus(SCNetworkConnectionRef _Nonnull connection) { Stop(__func__); }
CFStringRef _Nullable SCNetworkConnectionCopyServiceID(SCNetworkConnectionRef _Nonnull connection) { Stop(__func__); }
CFDictionaryRef _Nullable SCNetworkConnectionCopyStatistics(SCNetworkConnectionRef _Nonnull connection) { Stop(__func__); }
CFDictionaryRef _Nullable SCNetworkConnectionCopyUserOptions(SCNetworkConnectionRef _Nonnull connection) { Stop(__func__); }
Boolean SCNetworkConnectionCopyUserPreferences(CFDictionaryRef _Nullable selectionOptions, CFStringRef _Nullable * _Nonnull serviceID, CFDictionaryRef _Nullable * _Nonnull userOptions) { Stop(__func__); }
SCNetworkConnectionRef _Nullable SCNetworkConnectionCreateWithServiceID(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull serviceID, SCNetworkConnectionCallBack _Nullable callout, SCNetworkConnectionContext * _Nullable context) { Stop(__func__); }
SCNetworkConnectionStatus SCNetworkConnectionGetStatus(SCNetworkConnectionRef _Nonnull connection) { Stop(__func__); }
Boolean SCNetworkConnectionScheduleWithRunLoop(SCNetworkConnectionRef _Nonnull connection, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
Boolean SCNetworkConnectionSetDispatchQueue(SCNetworkConnectionRef _Nonnull connection, dispatch_queue_t _Nullable queue) { Stop(__func__); }
Boolean SCNetworkConnectionStart(SCNetworkConnectionRef _Nonnull connection, CFDictionaryRef _Nullable userOptions, Boolean linger) { Stop(__func__); }
Boolean SCNetworkConnectionStop(SCNetworkConnectionRef _Nonnull connection, Boolean forceDisconnect) { Stop(__func__); }
Boolean SCNetworkConnectionUnscheduleFromRunLoop(SCNetworkConnectionRef _Nonnull connection, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
Boolean SCNetworkInterfaceCopyMediaOptions(SCNetworkInterfaceRef _Nonnull interface, CFDictionaryRef _Nullable * _Nullable current, CFDictionaryRef _Nullable * _Nullable active, CFArrayRef _Nullable * _Nullable available, Boolean filter) { Stop(__func__); }
CFArrayRef _Nullable SCNetworkInterfaceCopyMediaSubTypeOptions(CFArrayRef _Nonnull available, CFStringRef _Nonnull subType) { Stop(__func__); }
CFArrayRef _Nullable SCNetworkInterfaceCopyMediaSubTypes(CFArrayRef _Nonnull available) { Stop(__func__); }
Boolean SCNetworkInterfaceForceConfigurationRefresh(SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
CFDictionaryRef _Nullable SCNetworkInterfaceGetExtendedConfiguration(SCNetworkInterfaceRef _Nonnull interface, CFStringRef _Nonnull extendedType) { Stop(__func__); }
Boolean SCNetworkInterfaceRefreshConfiguration(CFStringRef _Nonnull ifName) { Stop(__func__); }
Boolean SCNetworkInterfaceSetConfiguration(SCNetworkInterfaceRef _Nonnull interface, CFDictionaryRef _Nullable config) { Stop(__func__); }
Boolean SCNetworkInterfaceSetExtendedConfiguration(SCNetworkInterfaceRef _Nonnull interface, CFStringRef _Nonnull extendedType, CFDictionaryRef _Nullable config) { Stop(__func__); }
Boolean SCNetworkInterfaceSetMTU(SCNetworkInterfaceRef _Nonnull interface, int mtu) { Stop(__func__); }
Boolean SCNetworkInterfaceSetMediaOptions(SCNetworkInterfaceRef _Nonnull interface, CFStringRef _Nullable subtype, CFArrayRef _Nullable options) { Stop(__func__); }
CFArrayRef _Nonnull SCVLANInterfaceCopyAll(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
CFArrayRef _Nonnull SCVLANInterfaceCopyAvailablePhysicalInterfaces(void) { Stop(__func__); }
SCVLANInterfaceRef _Nullable SCVLANInterfaceCreate(SCPreferencesRef _Nonnull prefs, SCNetworkInterfaceRef _Nonnull physical, CFNumberRef _Nonnull tag) { Stop(__func__); }
CFDictionaryRef _Nullable SCVLANInterfaceGetOptions(SCVLANInterfaceRef _Nonnull vlan) { Stop(__func__); }
SCNetworkInterfaceRef _Nullable SCVLANInterfaceGetPhysicalInterface(SCVLANInterfaceRef _Nonnull vlan) { Stop(__func__); }
CFNumberRef _Nullable SCVLANInterfaceGetTag(SCVLANInterfaceRef _Nonnull vlan) { Stop(__func__); }
Boolean SCVLANInterfaceRemove(SCVLANInterfaceRef _Nonnull vlan) { Stop(__func__); }
Boolean SCVLANInterfaceSetLocalizedDisplayName(SCVLANInterfaceRef _Nonnull vlan, CFStringRef _Nonnull newName) { Stop(__func__); }
Boolean SCVLANInterfaceSetOptions(SCVLANInterfaceRef _Nonnull vlan, CFDictionaryRef _Nonnull newOptions) { Stop(__func__); }
Boolean SCVLANInterfaceSetPhysicalInterfaceAndTag(SCVLANInterfaceRef _Nonnull vlan, SCNetworkInterfaceRef _Nonnull physical, CFNumberRef _Nonnull tag) { Stop(__func__); }
