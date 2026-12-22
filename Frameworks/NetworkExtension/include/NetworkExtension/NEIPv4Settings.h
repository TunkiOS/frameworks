#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class NEIPv4Route;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEIPv4Settings : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithAddresses:(nonnull NSArray<NSString *> *)addresses subnetMasks:(nonnull NSArray<NSString *> *)subnetMasks API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
+ (nonnull instancetype)settingsWithAutomaticAddressing API_UNAVAILABLE(macos, ios, watchos, tvos);
@property (readonly) NSArray<NSString *> *addresses API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NSArray<NSString *> *subnetMasks API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *router API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nullable) NSArray<NEIPv4Route *> *includedRoutes API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSArray<NEIPv4Route *> *excludedRoutes API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#else
int (id);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEIPv4Route : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithDestinationAddress:(nonnull NSString *)address subnetMask:(nonnull NSString *)subnetMask API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NSString *destinationAddress API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NSString *destinationSubnetMask API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *gatewayAddress API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
+ (nonnull NEIPv4Route *const)defaultRoute API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#else
int (NEIPv4Route);
#endif

#ifdef __cplusplus
}
#endif
