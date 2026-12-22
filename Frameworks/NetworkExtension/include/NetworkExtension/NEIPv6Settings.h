#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class NEIPv6Route;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEIPv6Settings : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithAddresses:(nonnull NSArray<NSString *> *)addresses networkPrefixLengths:(nonnull NSArray<NSNumber *> *)networkPrefixLengths API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
+ (nonnull instancetype)settingsWithAutomaticAddressing API_UNAVAILABLE(macos, ios, watchos, tvos);
+ (nonnull instancetype)settingsWithLinkLocalAddressing API_UNAVAILABLE(macos, ios, watchos, tvos);
@property (readonly) NSArray<NSString *> *addresses API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NSArray<NSNumber *> *networkPrefixLengths API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSArray<NEIPv6Route *> *includedRoutes API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSArray<NEIPv6Route *> *excludedRoutes API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#else
int (id);
int (id);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEIPv6Route : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithDestinationAddress:(nonnull NSString *)address networkPrefixLength:(nonnull NSNumber *)networkPrefixLength API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NSString *destinationAddress API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NSNumber *destinationNetworkPrefixLength API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *gatewayAddress API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
+ (nonnull NEIPv6Route *const)defaultRoute API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#else
int (NEIPv6Route);
#endif

#ifdef __cplusplus
}
#endif
