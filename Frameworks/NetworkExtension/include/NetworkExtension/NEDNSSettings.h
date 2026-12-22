#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) NEDNSProtocol : NSInteger;
typedef enum NEDNSProtocol NEDNSProtocol;

enum API_AVAILABLE(macos(11.0), ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEDNSProtocol : NSInteger {
    NEDNSProtocolCleartext = 1,
    NEDNSProtocolTLS = 2,
    NEDNSProtocolHTTPS = 3
};
#else

enum API_AVAILABLE(macos(11.0), ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEDNSProtocolCleartext = 1,
    NEDNSProtocolTLS = 2,
    NEDNSProtocolHTTPS = 3
};
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEDNSSettings : NSObject <NSSecureCoding, NSCopying>
@property (readonly) NEDNSProtocol dnsProtocol API_AVAILABLE(ios(14.0), macos(11.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (nonnull instancetype)initWithServers:(nonnull NSArray<NSString *> *)servers API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NSArray<NSString *> *servers API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSArray<NSString *> *searchDomains API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *domainName API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSArray<NSString *> *matchDomains API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL matchDomainsNoSearch API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL allowFailover API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos);
@end

#else
int (id);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(11.0), ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEDNSOverTLSSettings : NEDNSSettings
@property (copy, nullable) NSString *serverName API_AVAILABLE(ios(14.0), macos(11.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSData *identityReference API_AVAILABLE(ios(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEDNSOverHTTPSSettings : NEDNSSettings
@property (copy, nullable) NSURL *serverURL API_AVAILABLE(ios(14.0), macos(11.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSData *identityReference API_AVAILABLE(ios(16.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
