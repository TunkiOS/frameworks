#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) NEHotspotNetworkSecurityType : NSInteger;
typedef enum NEHotspotNetworkSecurityType NEHotspotNetworkSecurityType;

enum API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0)) API_UNAVAILABLE(macos, tvos) NEHotspotNetworkSecurityType : NSInteger {
    NEHotspotNetworkSecurityTypeOpen = 0,
    NEHotspotNetworkSecurityTypeWEP = 1,
    NEHotspotNetworkSecurityTypePersonal = 2,
    NEHotspotNetworkSecurityTypeEnterprise = 3,
    NEHotspotNetworkSecurityTypeUnknown = 4
};
#else

enum API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0)) API_UNAVAILABLE(macos, tvos) {
    NEHotspotNetworkSecurityTypeOpen = 0,
    NEHotspotNetworkSecurityTypeWEP = 1,
    NEHotspotNetworkSecurityTypePersonal = 2,
    NEHotspotNetworkSecurityTypeEnterprise = 3,
    NEHotspotNetworkSecurityTypeUnknown = 4
};
#endif
#ifdef __OBJC__

API_AVAILABLE(ios(9.0), watchos(7.0), macCatalyst(14.0)) API_UNAVAILABLE(macos, tvos)
@interface NEHotspotNetwork : NSObject
@property (readonly) NSString * _Nonnull SSID API_AVAILABLE(ios(9.0), macCatalyst(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@property (readonly) NSString * _Nonnull BSSID API_AVAILABLE(ios(9.0), macCatalyst(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@property (readonly) NEHotspotNetworkSecurityType securityType API_AVAILABLE(ios(15.0), macCatalyst(15.0), watchos(8.0)) API_UNAVAILABLE(macos, tvos);
+ (void)fetchCurrentWithCompletionHandler:(nonnull void (^)(NEHotspotNetwork * _Nullable))completionHandler API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0)) API_UNAVAILABLE(macos, tvos);
@end

#endif

#ifdef __cplusplus
}
#endif
