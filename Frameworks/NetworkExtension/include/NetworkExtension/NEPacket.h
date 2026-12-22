#pragma once
#include <os/availability.h>
#include <netinet/in.h>
#include <NetworkExtension/NENetworkRule.h>
#ifdef __OBJC__

@class NEFlowMetaData;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEPacket : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithData:(nonnull NSData *)data protocolFamily:(sa_family_t)protocolFamily API_AVAILABLE(macos(10.12), ios(10.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy) NSData *data API_AVAILABLE(ios(10.0), macos(10.12), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) sa_family_t protocolFamily API_AVAILABLE(ios(10.0), macos(10.12), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NETrafficDirection direction API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nullable) NEFlowMetaData *metadata API_AVAILABLE(ios(10.0), macos(10.12)) API_UNAVAILABLE(tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
