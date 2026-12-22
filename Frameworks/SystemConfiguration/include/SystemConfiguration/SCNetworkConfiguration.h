#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <TargetConditionals.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SystemConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __SCNetworkInterface;
typedef const struct __SCNetworkInterface *SCNetworkInterfaceRef;
extern const CFStringRef kSCNetworkInterfaceType6to4 API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeBluetooth API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeBond API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeEthernet API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeFireWire API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeIEEE80211 API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeIPSec API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeIrDA API_DEPRECATED("No longer supported.", macos(10.4, 12.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeL2TP API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeModem API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypePPP API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypePPTP API_DEPRECATED("No longer supported.", macos(10.4, 10.12)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeSerial API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeVLAN API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeWWAN API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkInterfaceTypeIPv4 API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const SCNetworkInterfaceRef kSCNetworkInterfaceIPv4 API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
typedef SCNetworkInterfaceRef SCBondInterfaceRef;
struct __attribute__((objc_bridge(id))) __SCBondStatus;
typedef const struct __SCBondStatus *SCBondStatusRef;

enum {
    kSCBondStatusOK = 0,
    kSCBondStatusLinkInvalid = 1,
    kSCBondStatusNoPartner = 2,
    kSCBondStatusNotInActiveGroup = 3,
    kSCBondStatusUnknown = 999
};
extern const CFStringRef kSCBondStatusDeviceAggregationStatus API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCBondStatusDeviceCollecting API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCBondStatusDeviceDistributing API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
typedef SCNetworkInterfaceRef SCVLANInterfaceRef;
struct __attribute__((objc_bridge(id))) __SCNetworkProtocol;
typedef const struct __SCNetworkProtocol *SCNetworkProtocolRef;
extern const CFStringRef kSCNetworkProtocolTypeDNS API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkProtocolTypeIPv4 API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkProtocolTypeIPv6 API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkProtocolTypeProxies API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCNetworkProtocolTypeSMB API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
struct __attribute__((objc_bridge(id))) __SCNetworkService;
typedef const struct __SCNetworkService *SCNetworkServiceRef;
struct __attribute__((objc_bridge(id))) __SCNetworkSet;
typedef const struct __SCNetworkSet *SCNetworkSetRef;
CFTypeID SCNetworkInterfaceGetTypeID(void) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nonnull SCNetworkInterfaceCopyAll(void) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCNetworkInterfaceGetSupportedInterfaceTypes(SCNetworkInterfaceRef _Nonnull interface) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCNetworkInterfaceGetSupportedProtocolTypes(SCNetworkInterfaceRef _Nonnull interface) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkInterfaceRef _Nullable SCNetworkInterfaceCreateWithInterface(SCNetworkInterfaceRef _Nonnull interface, CFStringRef _Nonnull interfaceType) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCNetworkInterfaceGetBSDName(SCNetworkInterfaceRef _Nonnull interface) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCNetworkInterfaceGetConfiguration(SCNetworkInterfaceRef _Nonnull interface) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCNetworkInterfaceGetExtendedConfiguration(SCNetworkInterfaceRef _Nonnull interface, CFStringRef _Nonnull extendedType) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCNetworkInterfaceGetHardwareAddressString(SCNetworkInterfaceRef _Nonnull interface) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkInterfaceRef _Nullable SCNetworkInterfaceGetInterface(SCNetworkInterfaceRef _Nonnull interface) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCNetworkInterfaceGetInterfaceType(SCNetworkInterfaceRef _Nonnull interface) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCNetworkInterfaceGetLocalizedDisplayName(SCNetworkInterfaceRef _Nonnull interface) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkInterfaceSetConfiguration(SCNetworkInterfaceRef _Nonnull interface, CFDictionaryRef _Nullable config) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkInterfaceSetExtendedConfiguration(SCNetworkInterfaceRef _Nonnull interface, CFStringRef _Nonnull extendedType, CFDictionaryRef _Nullable config) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkInterfaceCopyMediaOptions(SCNetworkInterfaceRef _Nonnull interface, CFDictionaryRef _Nullable * _Nullable current, CFDictionaryRef _Nullable * _Nullable active, CFArrayRef _Nullable * _Nullable available, Boolean filter) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCNetworkInterfaceCopyMediaSubTypes(CFArrayRef _Nonnull available) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCNetworkInterfaceCopyMediaSubTypeOptions(CFArrayRef _Nonnull available, CFStringRef _Nonnull subType) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkInterfaceCopyMTU(SCNetworkInterfaceRef _Nonnull interface, int * _Nullable mtu_cur, int * _Nullable mtu_min, int * _Nullable mtu_max) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkInterfaceSetMediaOptions(SCNetworkInterfaceRef _Nonnull interface, CFStringRef _Nullable subtype, CFArrayRef _Nullable options) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkInterfaceSetMTU(SCNetworkInterfaceRef _Nonnull interface, int mtu) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkInterfaceForceConfigurationRefresh(SCNetworkInterfaceRef _Nonnull interface) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nonnull SCBondInterfaceCopyAll(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nonnull SCBondInterfaceCopyAvailableMemberInterfaces(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
SCBondInterfaceRef _Nullable SCBondInterfaceCreate(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCBondInterfaceRemove(SCBondInterfaceRef _Nonnull bond) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCBondInterfaceGetMemberInterfaces(SCBondInterfaceRef _Nonnull bond) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCBondInterfaceGetOptions(SCBondInterfaceRef _Nonnull bond) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCBondInterfaceSetMemberInterfaces(SCBondInterfaceRef _Nonnull bond, CFArrayRef _Nonnull members) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCBondInterfaceSetLocalizedDisplayName(SCBondInterfaceRef _Nonnull bond, CFStringRef _Nonnull newName) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCBondInterfaceSetOptions(SCBondInterfaceRef _Nonnull bond, CFDictionaryRef _Nonnull newOptions) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
SCBondStatusRef _Nullable SCBondInterfaceCopyStatus(SCBondInterfaceRef _Nonnull bond) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFTypeID SCBondStatusGetTypeID(void) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCBondStatusGetMemberInterfaces(SCBondStatusRef _Nonnull bondStatus) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCBondStatusGetInterfaceStatus(SCBondStatusRef _Nonnull bondStatus, SCNetworkInterfaceRef _Nullable interface) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nonnull SCVLANInterfaceCopyAll(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nonnull SCVLANInterfaceCopyAvailablePhysicalInterfaces(void) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
SCVLANInterfaceRef _Nullable SCVLANInterfaceCreate(SCPreferencesRef _Nonnull prefs, SCNetworkInterfaceRef _Nonnull physical, CFNumberRef _Nonnull tag) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCVLANInterfaceRemove(SCVLANInterfaceRef _Nonnull vlan) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkInterfaceRef _Nullable SCVLANInterfaceGetPhysicalInterface(SCVLANInterfaceRef _Nonnull vlan) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFNumberRef _Nullable SCVLANInterfaceGetTag(SCVLANInterfaceRef _Nonnull vlan) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCVLANInterfaceGetOptions(SCVLANInterfaceRef _Nonnull vlan) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCVLANInterfaceSetPhysicalInterfaceAndTag(SCVLANInterfaceRef _Nonnull vlan, SCNetworkInterfaceRef _Nonnull physical, CFNumberRef _Nonnull tag) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCVLANInterfaceSetLocalizedDisplayName(SCVLANInterfaceRef _Nonnull vlan, CFStringRef _Nonnull newName) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCVLANInterfaceSetOptions(SCVLANInterfaceRef _Nonnull vlan, CFDictionaryRef _Nonnull newOptions) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFTypeID SCNetworkProtocolGetTypeID(void) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCNetworkProtocolGetConfiguration(SCNetworkProtocolRef _Nonnull protocol) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkProtocolGetEnabled(SCNetworkProtocolRef _Nonnull protocol) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCNetworkProtocolGetProtocolType(SCNetworkProtocolRef _Nonnull protocol) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkProtocolSetConfiguration(SCNetworkProtocolRef _Nonnull protocol, CFDictionaryRef _Nullable config) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkProtocolSetEnabled(SCNetworkProtocolRef _Nonnull protocol, Boolean enabled) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFTypeID SCNetworkServiceGetTypeID(void) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkServiceAddProtocolType(SCNetworkServiceRef _Nonnull service, CFStringRef _Nonnull protocolType) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCNetworkServiceCopyAll(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCNetworkServiceCopyProtocols(SCNetworkServiceRef _Nonnull service) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkServiceRef _Nullable SCNetworkServiceCreate(SCPreferencesRef _Nonnull prefs, SCNetworkInterfaceRef _Nonnull interface) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkServiceRef _Nullable SCNetworkServiceCopy(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull serviceID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkServiceEstablishDefaultConfiguration(SCNetworkServiceRef _Nonnull service) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkServiceGetEnabled(SCNetworkServiceRef _Nonnull service) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkInterfaceRef _Nullable SCNetworkServiceGetInterface(SCNetworkServiceRef _Nonnull service) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCNetworkServiceGetName(SCNetworkServiceRef _Nonnull service) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkProtocolRef _Nullable SCNetworkServiceCopyProtocol(SCNetworkServiceRef _Nonnull service, CFStringRef _Nonnull protocolType) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCNetworkServiceGetServiceID(SCNetworkServiceRef _Nonnull service) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkServiceRemove(SCNetworkServiceRef _Nonnull service) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkServiceRemoveProtocolType(SCNetworkServiceRef _Nonnull service, CFStringRef _Nonnull protocolType) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkServiceSetEnabled(SCNetworkServiceRef _Nonnull service, Boolean enabled) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkServiceSetName(SCNetworkServiceRef _Nonnull service, CFStringRef _Nullable name) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFTypeID SCNetworkSetGetTypeID(void) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkSetAddService(SCNetworkSetRef _Nonnull set, SCNetworkServiceRef _Nonnull service) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkSetContainsInterface(SCNetworkSetRef _Nonnull set, SCNetworkInterfaceRef _Nonnull interface) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCNetworkSetCopyAll(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkSetRef _Nullable SCNetworkSetCopyCurrent(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCNetworkSetCopyServices(SCNetworkSetRef _Nonnull set) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkSetRef _Nullable SCNetworkSetCreate(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkSetRef _Nullable SCNetworkSetCopy(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull setID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCNetworkSetGetName(SCNetworkSetRef _Nonnull set) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCNetworkSetGetSetID(SCNetworkSetRef _Nonnull set) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCNetworkSetGetServiceOrder(SCNetworkSetRef _Nonnull set) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkSetRemove(SCNetworkSetRef _Nonnull set) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkSetRemoveService(SCNetworkSetRef _Nonnull set, SCNetworkServiceRef _Nonnull service) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkSetSetCurrent(SCNetworkSetRef _Nonnull set) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkSetSetName(SCNetworkSetRef _Nonnull set, CFStringRef _Nullable name) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkSetSetServiceOrder(SCNetworkSetRef _Nonnull set, CFArrayRef _Nonnull newOrder) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
