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

CFArrayRef _Nullable CNCopySupportedInterfaces(void) { Stop(__func__); }
Boolean CNMarkPortalOffline(CFStringRef _Nonnull interfaceName) { Stop(__func__); }
Boolean CNMarkPortalOnline(CFStringRef _Nonnull interfaceName) { Stop(__func__); }
Boolean CNSetSupportedSSIDs(CFArrayRef _Nonnull ssidArray) { Stop(__func__); }
UInt8 * _Nullable DHCPClientPreferencesCopyApplicationOptions(CFStringRef _Nonnull applicationID, CFIndex * _Nonnull count) { Stop(__func__); }
Boolean DHCPClientPreferencesSetApplicationOptions(CFStringRef _Nonnull applicationID, const UInt8 * _Nullable options, CFIndex count) { Stop(__func__); }
CFDateRef _Nullable DHCPInfoGetLeaseExpirationTime(CFDictionaryRef _Nonnull info) { Stop(__func__); }
CFDateRef _Nullable DHCPInfoGetLeaseStartTime(CFDictionaryRef _Nonnull info) { Stop(__func__); }
CFDataRef _Nullable DHCPInfoGetOptionData(CFDictionaryRef _Nonnull info, UInt8 code) { Stop(__func__); }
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
CFErrorRef _Nonnull SCCopyLastError(void) { Stop(__func__); }
Boolean SCDynamicStoreAddTemporaryValue(SCDynamicStoreRef _Nonnull store, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) { Stop(__func__); }
Boolean SCDynamicStoreAddValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) { Stop(__func__); }
CFStringRef _Nullable SCDynamicStoreCopyComputerName(SCDynamicStoreRef _Nullable store, CFStringEncoding * _Nullable nameEncoding) { Stop(__func__); }
CFStringRef _Nullable SCDynamicStoreCopyConsoleUser(SCDynamicStoreRef _Nullable store, uid_t * _Nullable uid, gid_t * _Nullable gid) { Stop(__func__); }
CFDictionaryRef _Nullable SCDynamicStoreCopyDHCPInfo(SCDynamicStoreRef _Nullable store, CFStringRef _Nullable serviceID) { Stop(__func__); }
CFArrayRef _Nullable SCDynamicStoreCopyKeyList(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull pattern) { Stop(__func__); }
CFStringRef _Nullable SCDynamicStoreCopyLocalHostName(SCDynamicStoreRef _Nullable store) { Stop(__func__); }
CFStringRef _Nullable SCDynamicStoreCopyLocation(SCDynamicStoreRef _Nullable store) { Stop(__func__); }
CFDictionaryRef _Nullable SCDynamicStoreCopyMultiple(SCDynamicStoreRef _Nullable store, CFArrayRef _Nullable keys, CFArrayRef _Nullable patterns) { Stop(__func__); }
CFArrayRef _Nullable SCDynamicStoreCopyNotifiedKeys(SCDynamicStoreRef _Nonnull store) { Stop(__func__); }
CFDictionaryRef _Nullable SCDynamicStoreCopyProxies(SCDynamicStoreRef _Nullable store) { Stop(__func__); }
CFPropertyListRef _Nullable SCDynamicStoreCopyValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key) { Stop(__func__); }
SCDynamicStoreRef _Nullable SCDynamicStoreCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, SCDynamicStoreCallBack _Nullable callout, SCDynamicStoreContext * _Nullable context) { Stop(__func__); }
CFRunLoopSourceRef _Nullable SCDynamicStoreCreateRunLoopSource(CFAllocatorRef _Nullable allocator, SCDynamicStoreRef _Nonnull store, CFIndex order) { Stop(__func__); }
SCDynamicStoreRef _Nullable SCDynamicStoreCreateWithOptions(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, CFDictionaryRef _Nullable storeOptions, SCDynamicStoreCallBack _Nullable callout, SCDynamicStoreContext * _Nullable context) { Stop(__func__); }
CFTypeID SCDynamicStoreGetTypeID(void) { Stop(__func__); }
CFStringRef _Nonnull SCDynamicStoreKeyCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull fmt, ...) { Stop(__func__); }
CFStringRef _Nonnull SCDynamicStoreKeyCreateComputerName(CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFStringRef _Nonnull SCDynamicStoreKeyCreateConsoleUser(CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFStringRef _Nonnull SCDynamicStoreKeyCreateHostNames(CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFStringRef _Nonnull SCDynamicStoreKeyCreateLocation(CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkGlobalEntity(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain, CFStringRef _Nonnull entity) { Stop(__func__); }
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkInterface(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain) { Stop(__func__); }
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkInterfaceEntity(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain, CFStringRef _Nonnull ifname, CFStringRef _Nullable entity) { Stop(__func__); }
CFStringRef _Nonnull SCDynamicStoreKeyCreateNetworkServiceEntity(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull domain, CFStringRef _Nonnull serviceID, CFStringRef _Nullable entity) { Stop(__func__); }
CFStringRef _Nonnull SCDynamicStoreKeyCreateProxies(CFAllocatorRef _Nullable allocator) { Stop(__func__); }
Boolean SCDynamicStoreNotifyValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key) { Stop(__func__); }
Boolean SCDynamicStoreRemoveValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key) { Stop(__func__); }
Boolean SCDynamicStoreSetDispatchQueue(SCDynamicStoreRef _Nonnull store, dispatch_queue_t _Nullable queue) { Stop(__func__); }
Boolean SCDynamicStoreSetMultiple(SCDynamicStoreRef _Nullable store, CFDictionaryRef _Nullable keysToSet, CFArrayRef _Nullable keysToRemove, CFArrayRef _Nullable keysToNotify) { Stop(__func__); }
Boolean SCDynamicStoreSetNotificationKeys(SCDynamicStoreRef _Nonnull store, CFArrayRef _Nullable keys, CFArrayRef _Nullable patterns) { Stop(__func__); }
Boolean SCDynamicStoreSetValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) { Stop(__func__); }
int SCError(void) { Stop(__func__); }
const char * _Nonnull SCErrorString(int status) { Stop(__func__); }
Boolean SCNetworkCheckReachabilityByAddress(const struct sockaddr * _Nonnull address, socklen_t addrlen, SCNetworkConnectionFlags * _Nonnull flags) { Stop(__func__); }
Boolean SCNetworkCheckReachabilityByName(const char * _Nonnull nodename, SCNetworkConnectionFlags * _Nonnull flags) { Stop(__func__); }
CFDictionaryRef _Nullable SCNetworkConnectionCopyExtendedStatus(SCNetworkConnectionRef _Nonnull connection) { Stop(__func__); }
CFStringRef _Nullable SCNetworkConnectionCopyServiceID(SCNetworkConnectionRef _Nonnull connection) { Stop(__func__); }
CFDictionaryRef _Nullable SCNetworkConnectionCopyStatistics(SCNetworkConnectionRef _Nonnull connection) { Stop(__func__); }
CFDictionaryRef _Nullable SCNetworkConnectionCopyUserOptions(SCNetworkConnectionRef _Nonnull connection) { Stop(__func__); }
Boolean SCNetworkConnectionCopyUserPreferences(CFDictionaryRef _Nullable selectionOptions, CFStringRef _Nullable * _Nonnull serviceID, CFDictionaryRef _Nullable * _Nonnull userOptions) { Stop(__func__); }
SCNetworkConnectionRef _Nullable SCNetworkConnectionCreateWithServiceID(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull serviceID, SCNetworkConnectionCallBack _Nullable callout, SCNetworkConnectionContext * _Nullable context) { Stop(__func__); }
SCNetworkConnectionStatus SCNetworkConnectionGetStatus(SCNetworkConnectionRef _Nonnull connection) { Stop(__func__); }
CFTypeID SCNetworkConnectionGetTypeID(void) { Stop(__func__); }
Boolean SCNetworkConnectionScheduleWithRunLoop(SCNetworkConnectionRef _Nonnull connection, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
Boolean SCNetworkConnectionSetDispatchQueue(SCNetworkConnectionRef _Nonnull connection, dispatch_queue_t _Nullable queue) { Stop(__func__); }
Boolean SCNetworkConnectionStart(SCNetworkConnectionRef _Nonnull connection, CFDictionaryRef _Nullable userOptions, Boolean linger) { Stop(__func__); }
Boolean SCNetworkConnectionStop(SCNetworkConnectionRef _Nonnull connection, Boolean forceDisconnect) { Stop(__func__); }
Boolean SCNetworkConnectionUnscheduleFromRunLoop(SCNetworkConnectionRef _Nonnull connection, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
CFArrayRef _Nonnull SCNetworkInterfaceCopyAll(void) { Stop(__func__); }
Boolean SCNetworkInterfaceCopyMTU(SCNetworkInterfaceRef _Nonnull interface, int * _Nullable mtu_cur, int * _Nullable mtu_min, int * _Nullable mtu_max) { Stop(__func__); }
Boolean SCNetworkInterfaceCopyMediaOptions(SCNetworkInterfaceRef _Nonnull interface, CFDictionaryRef _Nullable * _Nullable current, CFDictionaryRef _Nullable * _Nullable active, CFArrayRef _Nullable * _Nullable available, Boolean filter) { Stop(__func__); }
CFArrayRef _Nullable SCNetworkInterfaceCopyMediaSubTypeOptions(CFArrayRef _Nonnull available, CFStringRef _Nonnull subType) { Stop(__func__); }
CFArrayRef _Nullable SCNetworkInterfaceCopyMediaSubTypes(CFArrayRef _Nonnull available) { Stop(__func__); }
SCNetworkInterfaceRef _Nullable SCNetworkInterfaceCreateWithInterface(SCNetworkInterfaceRef _Nonnull interface, CFStringRef _Nonnull interfaceType) { Stop(__func__); }
Boolean SCNetworkInterfaceForceConfigurationRefresh(SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
CFStringRef _Nullable SCNetworkInterfaceGetBSDName(SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
CFDictionaryRef _Nullable SCNetworkInterfaceGetConfiguration(SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
CFDictionaryRef _Nullable SCNetworkInterfaceGetExtendedConfiguration(SCNetworkInterfaceRef _Nonnull interface, CFStringRef _Nonnull extendedType) { Stop(__func__); }
CFStringRef _Nullable SCNetworkInterfaceGetHardwareAddressString(SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
SCNetworkInterfaceRef _Nullable SCNetworkInterfaceGetInterface(SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
CFStringRef _Nullable SCNetworkInterfaceGetInterfaceType(SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
CFStringRef _Nullable SCNetworkInterfaceGetLocalizedDisplayName(SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
CFArrayRef _Nullable SCNetworkInterfaceGetSupportedInterfaceTypes(SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
CFArrayRef _Nullable SCNetworkInterfaceGetSupportedProtocolTypes(SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
CFTypeID SCNetworkInterfaceGetTypeID(void) { Stop(__func__); }
Boolean SCNetworkInterfaceRefreshConfiguration(CFStringRef _Nonnull ifName) { Stop(__func__); }
Boolean SCNetworkInterfaceSetConfiguration(SCNetworkInterfaceRef _Nonnull interface, CFDictionaryRef _Nullable config) { Stop(__func__); }
Boolean SCNetworkInterfaceSetExtendedConfiguration(SCNetworkInterfaceRef _Nonnull interface, CFStringRef _Nonnull extendedType, CFDictionaryRef _Nullable config) { Stop(__func__); }
Boolean SCNetworkInterfaceSetMTU(SCNetworkInterfaceRef _Nonnull interface, int mtu) { Stop(__func__); }
Boolean SCNetworkInterfaceSetMediaOptions(SCNetworkInterfaceRef _Nonnull interface, CFStringRef _Nullable subtype, CFArrayRef _Nullable options) { Stop(__func__); }
CFDictionaryRef _Nullable SCNetworkProtocolGetConfiguration(SCNetworkProtocolRef _Nonnull protocol) { Stop(__func__); }
Boolean SCNetworkProtocolGetEnabled(SCNetworkProtocolRef _Nonnull protocol) { Stop(__func__); }
CFStringRef _Nullable SCNetworkProtocolGetProtocolType(SCNetworkProtocolRef _Nonnull protocol) { Stop(__func__); }
CFTypeID SCNetworkProtocolGetTypeID(void) { Stop(__func__); }
Boolean SCNetworkProtocolSetConfiguration(SCNetworkProtocolRef _Nonnull protocol, CFDictionaryRef _Nullable config) { Stop(__func__); }
Boolean SCNetworkProtocolSetEnabled(SCNetworkProtocolRef _Nonnull protocol, Boolean enabled) { Stop(__func__); }
SCNetworkReachabilityRef _Nullable SCNetworkReachabilityCreateWithAddress(CFAllocatorRef _Nullable allocator, const struct sockaddr * _Nonnull address) { Stop(__func__); }
SCNetworkReachabilityRef _Nullable SCNetworkReachabilityCreateWithAddressPair(CFAllocatorRef _Nullable allocator, const struct sockaddr * _Nullable localAddress, const struct sockaddr * _Nullable remoteAddress) { Stop(__func__); }
SCNetworkReachabilityRef _Nullable SCNetworkReachabilityCreateWithName(CFAllocatorRef _Nullable allocator, const char * _Nonnull nodename) { Stop(__func__); }
Boolean SCNetworkReachabilityGetFlags(SCNetworkReachabilityRef _Nonnull target, SCNetworkReachabilityFlags * _Nonnull flags) { Stop(__func__); }
CFTypeID SCNetworkReachabilityGetTypeID(void) { Stop(__func__); }
Boolean SCNetworkReachabilityScheduleWithRunLoop(SCNetworkReachabilityRef _Nonnull target, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
Boolean SCNetworkReachabilitySetCallback(SCNetworkReachabilityRef _Nonnull target, SCNetworkReachabilityCallBack _Nullable callout, SCNetworkReachabilityContext * _Nullable context) { Stop(__func__); }
Boolean SCNetworkReachabilitySetDispatchQueue(SCNetworkReachabilityRef _Nonnull target, dispatch_queue_t _Nullable queue) { Stop(__func__); }
Boolean SCNetworkReachabilityUnscheduleFromRunLoop(SCNetworkReachabilityRef _Nonnull target, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
Boolean SCNetworkServiceAddProtocolType(SCNetworkServiceRef _Nonnull service, CFStringRef _Nonnull protocolType) { Stop(__func__); }
SCNetworkServiceRef _Nullable SCNetworkServiceCopy(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull serviceID) { Stop(__func__); }
CFArrayRef _Nullable SCNetworkServiceCopyAll(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
SCNetworkProtocolRef _Nullable SCNetworkServiceCopyProtocol(SCNetworkServiceRef _Nonnull service, CFStringRef _Nonnull protocolType) { Stop(__func__); }
CFArrayRef _Nullable SCNetworkServiceCopyProtocols(SCNetworkServiceRef _Nonnull service) { Stop(__func__); }
SCNetworkServiceRef _Nullable SCNetworkServiceCreate(SCPreferencesRef _Nonnull prefs, SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
Boolean SCNetworkServiceEstablishDefaultConfiguration(SCNetworkServiceRef _Nonnull service) { Stop(__func__); }
Boolean SCNetworkServiceGetEnabled(SCNetworkServiceRef _Nonnull service) { Stop(__func__); }
SCNetworkInterfaceRef _Nullable SCNetworkServiceGetInterface(SCNetworkServiceRef _Nonnull service) { Stop(__func__); }
CFStringRef _Nullable SCNetworkServiceGetName(SCNetworkServiceRef _Nonnull service) { Stop(__func__); }
CFStringRef _Nullable SCNetworkServiceGetServiceID(SCNetworkServiceRef _Nonnull service) { Stop(__func__); }
CFTypeID SCNetworkServiceGetTypeID(void) { Stop(__func__); }
Boolean SCNetworkServiceRemove(SCNetworkServiceRef _Nonnull service) { Stop(__func__); }
Boolean SCNetworkServiceRemoveProtocolType(SCNetworkServiceRef _Nonnull service, CFStringRef _Nonnull protocolType) { Stop(__func__); }
Boolean SCNetworkServiceSetEnabled(SCNetworkServiceRef _Nonnull service, Boolean enabled) { Stop(__func__); }
Boolean SCNetworkServiceSetName(SCNetworkServiceRef _Nonnull service, CFStringRef _Nullable name) { Stop(__func__); }
Boolean SCNetworkSetAddService(SCNetworkSetRef _Nonnull set, SCNetworkServiceRef _Nonnull service) { Stop(__func__); }
Boolean SCNetworkSetContainsInterface(SCNetworkSetRef _Nonnull set, SCNetworkInterfaceRef _Nonnull interface) { Stop(__func__); }
SCNetworkSetRef _Nullable SCNetworkSetCopy(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull setID) { Stop(__func__); }
CFArrayRef _Nullable SCNetworkSetCopyAll(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
SCNetworkSetRef _Nullable SCNetworkSetCopyCurrent(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
CFArrayRef _Nullable SCNetworkSetCopyServices(SCNetworkSetRef _Nonnull set) { Stop(__func__); }
SCNetworkSetRef _Nullable SCNetworkSetCreate(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
CFStringRef _Nullable SCNetworkSetGetName(SCNetworkSetRef _Nonnull set) { Stop(__func__); }
CFArrayRef _Nullable SCNetworkSetGetServiceOrder(SCNetworkSetRef _Nonnull set) { Stop(__func__); }
CFStringRef _Nullable SCNetworkSetGetSetID(SCNetworkSetRef _Nonnull set) { Stop(__func__); }
CFTypeID SCNetworkSetGetTypeID(void) { Stop(__func__); }
Boolean SCNetworkSetRemove(SCNetworkSetRef _Nonnull set) { Stop(__func__); }
Boolean SCNetworkSetRemoveService(SCNetworkSetRef _Nonnull set, SCNetworkServiceRef _Nonnull service) { Stop(__func__); }
Boolean SCNetworkSetSetCurrent(SCNetworkSetRef _Nonnull set) { Stop(__func__); }
Boolean SCNetworkSetSetName(SCNetworkSetRef _Nonnull set, CFStringRef _Nullable name) { Stop(__func__); }
Boolean SCNetworkSetSetServiceOrder(SCNetworkSetRef _Nonnull set, CFArrayRef _Nonnull newOrder) { Stop(__func__); }
Boolean SCPreferencesAddValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) { Stop(__func__); }
Boolean SCPreferencesApplyChanges(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
Boolean SCPreferencesCommitChanges(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
CFArrayRef _Nullable SCPreferencesCopyKeyList(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
SCPreferencesRef _Nullable SCPreferencesCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, CFStringRef _Nullable prefsID) { Stop(__func__); }
SCPreferencesRef _Nullable SCPreferencesCreateWithAuthorization(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, CFStringRef _Nullable prefsID, AuthorizationRef _Nullable authorization) { Stop(__func__); }
CFDataRef _Nullable SCPreferencesGetSignature(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
CFTypeID SCPreferencesGetTypeID(void) { Stop(__func__); }
CFPropertyListRef _Nullable SCPreferencesGetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key) { Stop(__func__); }
Boolean SCPreferencesLock(SCPreferencesRef _Nonnull prefs, Boolean wait) { Stop(__func__); }
CFStringRef _Nullable SCPreferencesPathCreateUniqueChild(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull prefix) { Stop(__func__); }
CFStringRef _Nullable SCPreferencesPathGetLink(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path) { Stop(__func__); }
CFDictionaryRef _Nullable SCPreferencesPathGetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path) { Stop(__func__); }
Boolean SCPreferencesPathRemoveValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path) { Stop(__func__); }
Boolean SCPreferencesPathSetLink(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path, CFStringRef _Nonnull link) { Stop(__func__); }
Boolean SCPreferencesPathSetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path, CFDictionaryRef _Nonnull value) { Stop(__func__); }
Boolean SCPreferencesRemoveValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key) { Stop(__func__); }
Boolean SCPreferencesScheduleWithRunLoop(SCPreferencesRef _Nonnull prefs, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
Boolean SCPreferencesSetCallback(SCPreferencesRef _Nonnull prefs, SCPreferencesCallBack _Nullable callout, SCPreferencesContext * _Nullable context) { Stop(__func__); }
Boolean SCPreferencesSetComputerName(SCPreferencesRef _Nonnull prefs, CFStringRef _Nullable name, CFStringEncoding nameEncoding) { Stop(__func__); }
Boolean SCPreferencesSetDispatchQueue(SCPreferencesRef _Nonnull prefs, dispatch_queue_t _Nullable queue) { Stop(__func__); }
Boolean SCPreferencesSetLocalHostName(SCPreferencesRef _Nonnull prefs, CFStringRef _Nullable name) { Stop(__func__); }
Boolean SCPreferencesSetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) { Stop(__func__); }
void SCPreferencesSynchronize(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
Boolean SCPreferencesUnlock(SCPreferencesRef _Nonnull prefs) { Stop(__func__); }
Boolean SCPreferencesUnscheduleFromRunLoop(SCPreferencesRef _Nonnull prefs, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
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
