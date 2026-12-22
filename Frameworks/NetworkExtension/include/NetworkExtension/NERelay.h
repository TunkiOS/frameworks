#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NERelay : NSObject <NSCopying, NSSecureCoding>
@property (copy, nullable) NSURL *HTTP3RelayURL;
@property (copy, nullable) NSURL *HTTP2RelayURL;
@property (copy, nullable) NSURL *dnsOverHTTPSURL;
@property (copy, nullable) NSString *syntheticDNSAnswerIPv4Prefix;
@property (copy, nullable) NSString *syntheticDNSAnswerIPv6Prefix;
@property (copy) NSDictionary<NSString *,NSString *> * _Nonnull additionalHTTPHeaderFields;
@property (copy, nullable) NSArray<NSData *> *rawPublicKeys;
@property (copy, nullable) NSData *identityData;
@property (copy, nullable) NSString *identityDataPassword;
@end

#ifdef __cplusplus
}
#endif
