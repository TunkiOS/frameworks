#pragma once
#include <os/availability.h>
#include <Network/Network.h>
#include <NetworkExtension/NENetworkRule.h>

#define NEFilterFlowBytesMax UINT64_MAX
#ifdef __OBJC__

@class NWEndpoint;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.15), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEFilterFlow : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nullable) NSURL *URL API_AVAILABLE(ios(9.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nullable) NSData *sourceAppUniqueIdentifier API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nullable) NSString *sourceAppIdentifier API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nullable) NSString *sourceAppVersion API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly) NETrafficDirection direction API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nullable) NSData *sourceAppAuditToken API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nullable) NSData *sourceProcessAuditToken API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly) NSUUID * _Nonnull identifier API_AVAILABLE(ios(13.1), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface NEFilterBrowserFlow : NEFilterFlow <NSSecureCoding, NSCopying>
@property (readonly, nullable) NSURLRequest *request API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nullable) NSURLResponse *response API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nullable) NSURL *parentURL API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

API_AVAILABLE(macos(10.15), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEFilterSocketFlow : NEFilterFlow <NSSecureCoding, NSCopying>
@property (readonly, nullable) nw_endpoint_t remoteFlowEndpoint API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nullable) NWEndpoint *remoteEndpoint API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.15, 15.0), visionos(1.0, 2.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nullable) NSString *remoteHostname API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nullable) nw_endpoint_t localFlowEndpoint API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nullable) NWEndpoint *localEndpoint API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.15, 15.0), visionos(1.0, 2.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) int socketFamily API_AVAILABLE(ios(9.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) int socketType API_AVAILABLE(ios(9.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) int socketProtocol API_AVAILABLE(ios(9.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
