#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEFilterProviderConfiguration : NSObject <NSSecureCoding, NSCopying>
@property BOOL filterBrowsers API_AVAILABLE(ios(9.0)) API_DEPRECATED("No longer supported.", macos(10.11, 10.15)) API_UNAVAILABLE(tvos, watchos);
@property BOOL filterSockets API_AVAILABLE(ios(9.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property BOOL filterPackets API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nullable) NSDictionary<NSString *,id> *vendorConfiguration API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSString *serverAddress API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSString *username API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSString *organization API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSData *passwordReference API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSData *identityReference API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSString *filterDataProviderBundleIdentifier API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nullable) NSString *filterPacketProviderBundleIdentifier API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
