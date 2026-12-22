#pragma once
#include <os/availability.h>
#include <Network/Network.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) NENetworkRuleProtocol : NSInteger;
typedef enum NENetworkRuleProtocol NENetworkRuleProtocol;

enum __attribute__((swift_name("NENetworkRule.Protocol"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) NENetworkRuleProtocol : NSInteger {
    NENetworkRuleProtocolAny = 0,
    NENetworkRuleProtocolTCP = 1,
    NENetworkRuleProtocolUDP = 2
};
#else

enum __attribute__((swift_name("NENetworkRule.Protocol"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) {
    NENetworkRuleProtocolAny = 0,
    NENetworkRuleProtocolTCP = 1,
    NENetworkRuleProtocolUDP = 2
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NETrafficDirection : NSInteger;
typedef enum NETrafficDirection NETrafficDirection;

enum API_AVAILABLE(macos(10.15), ios(13.0)) API_UNAVAILABLE(watchos, tvos) NETrafficDirection : NSInteger {
    NETrafficDirectionAny = 0,
    NETrafficDirectionInbound = 1,
    NETrafficDirectionOutbound = 2
};
#else
typedef NSInteger NETrafficDirection;

enum API_AVAILABLE(macos(10.15), ios(13.0)) API_UNAVAILABLE(watchos, tvos) {
    NETrafficDirectionAny = 0,
    NETrafficDirectionInbound = 1,
    NETrafficDirectionOutbound = 2
};
#endif
#ifdef __OBJC__
@class NWHostEndpoint;

API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos)
@interface NENetworkRule : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithDestinationNetworkEndpoint:(nonnull nw_endpoint_t)networkEndpoint prefix:(NSUInteger)destinationPrefix protocol:(NENetworkRuleProtocol)protocol API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);
- (nonnull instancetype)initWithDestinationNetwork:(nonnull NWHostEndpoint *)networkEndpoint prefix:(NSUInteger)destinationPrefix protocol:(NENetworkRuleProtocol)protocol API_DEPRECATED("No longer supported.", macos(10.15, 15.0), ios(13.0, 18.0), watchos(6.0, 11.0), tvos(13.0, 18.0), visionos(1.0, 2.0));
- (nonnull instancetype)initWithDestinationHostEndpoint:(nonnull nw_endpoint_t)hostEndpoint protocol:(NENetworkRuleProtocol)protocol API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);
- (nonnull instancetype)initWithDestinationHost:(nonnull NWHostEndpoint *)hostEndpoint protocol:(NENetworkRuleProtocol)protocol API_DEPRECATED("No longer supported.", macos(10.15, 15.0), ios(13.0, 18.0), watchos(6.0, 11.0), tvos(13.0, 18.0), visionos(1.0, 2.0));
- (nonnull instancetype)initWithRemoteNetworkEndpoint:(nullable nw_endpoint_t)remoteNetwork remotePrefix:(NSUInteger)remotePrefix localNetworkEndpoint:(nullable nw_endpoint_t)localNetwork localPrefix:(NSUInteger)localPrefix protocol:(NENetworkRuleProtocol)protocol direction:(NETrafficDirection)direction API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);
- (nonnull instancetype)initWithRemoteNetwork:(nullable NWHostEndpoint *)remoteNetwork remotePrefix:(NSUInteger)remotePrefix localNetwork:(nullable NWHostEndpoint *)localNetwork localPrefix:(NSUInteger)localPrefix protocol:(NENetworkRuleProtocol)protocol direction:(NETrafficDirection)direction API_DEPRECATED("No longer supported.", macos(10.15, 15.0), ios(13.0, 18.0), watchos(6.0, 11.0), tvos(13.0, 18.0), visionos(1.0, 2.0));
@property (readonly, nullable) nw_endpoint_t matchRemoteHostOrNetworkEndpoint API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly, nullable) NWHostEndpoint *matchRemoteEndpoint API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0), tvos(13.0, 18.0), watchos(6.0, 11.0), visionos(1.0, 2.0));
@property (readonly) NSUInteger matchRemotePrefix API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nullable) nw_endpoint_t matchLocalNetworkEndpoint API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly, nullable) NWHostEndpoint *matchLocalNetwork API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0), tvos(13.0, 18.0), watchos(6.0, 11.0), visionos(1.0, 2.0));
@property (readonly) NSUInteger matchLocalPrefix API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly) NENetworkRuleProtocol matchProtocol API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly) NETrafficDirection matchDirection API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#else
int (id);
int (id);
int (id);
int (id);
int (id);
#endif

#ifdef __cplusplus
}
#endif
