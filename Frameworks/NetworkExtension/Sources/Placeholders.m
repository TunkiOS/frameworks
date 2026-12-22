// Placeholder bodies for what NetworkExtension declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <NetworkExtension/NetworkExtension.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Network\"");
__asm__(".linker_option \"-framework\", \"Security\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "NetworkExtension: %s is not implemented\n", name);
    abort();
}


@implementation NEAppProxyFlow
- (void)openWithLocalFlowEndpoint:(nullable nw_endpoint_t)localEndpoint completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)openWithLocalEndpoint:(nullable NWHostEndpoint *)localEndpoint completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)closeReadWithError:(nullable NSError *)error { Stop(__func__); }
- (void)closeWriteWithError:(nullable NSError *)error { Stop(__func__); }
- (void)setMetadata:(nonnull nw_parameters_t)parameters { Stop(__func__); }
- (NEFlowMetaData *)metaData { Stop(__func__); }
- (nw_interface_t)networkInterface { Stop(__func__); }
- (void)setNetworkInterface:(nw_interface_t)value { Stop(__func__); }
- (NSString *)remoteHostname { Stop(__func__); }
- (BOOL)isBound { Stop(__func__); }
@end

@implementation NEAppProxyProvider
- (void)startProxyWithOptions:(nullable NSDictionary<NSString *,id> *)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)stopProxyWithReason:(NEProviderStopReason)reason completionHandler:(nonnull void (^)(void))completionHandler { Stop(__func__); }
- (void)cancelProxyWithError:(nullable NSError *)error { Stop(__func__); }
- (BOOL)handleNewFlow:(nonnull NEAppProxyFlow *)flow { Stop(__func__); }
- (BOOL)handleNewUDPFlow:(nonnull NEAppProxyUDPFlow *)flow initialRemoteFlowEndpoint:(nonnull nw_endpoint_t)remoteEndpoint { Stop(__func__); }
- (BOOL)handleNewUDPFlow:(nonnull NEAppProxyUDPFlow *)flow initialRemoteEndpoint:(nonnull NWEndpoint *)remoteEndpoint { Stop(__func__); }
@end

@implementation NEAppProxyProviderManager
+ (void)loadAllFromPreferencesWithCompletionHandler:(nonnull void (^)(NSArray<NEAppProxyProviderManager *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation NEAppProxyTCPFlow
- (void)readDataWithCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)writeData:(nonnull NSData *)data withCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nw_endpoint_t)remoteFlowEndpoint { Stop(__func__); }
- (NWEndpoint *)remoteEndpoint { Stop(__func__); }
@end

@implementation NEAppProxyUDPFlow
- (void)readDatagramsAndFlowEndpointsWithCompletionHandler:(nonnull void (^)(NSArray<NSData *> * _Nullable __strong, NWEndpointArray * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)readDatagramsWithCompletionHandler:(nonnull void (^)(NSArray<NSData *> * _Nullable __strong, NSArray<NWEndpoint *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)writeDatagrams:(nonnull NSArray<NSData *> *)datagrams sentByFlowEndpoints:(nonnull NWEndpointArray *)remoteEndpoints completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)writeDatagrams:(nonnull NSArray<NSData *> *)datagrams sentByEndpoints:(nonnull NSArray<NWEndpoint *> *)remoteEndpoints completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nw_endpoint_t)localFlowEndpoint { Stop(__func__); }
- (NWEndpoint *)localEndpoint { Stop(__func__); }
@end

@implementation NEAppRule
- (nonnull instancetype)initWithSigningIdentifier:(nonnull NSString *)signingIdentifier designatedRequirement:(nonnull NSString *)designatedRequirement { Stop(__func__); }
- (NSString *)matchSigningIdentifier { Stop(__func__); }
- (NSString *)matchDesignatedRequirement { Stop(__func__); }
- (NSString *)matchPath { Stop(__func__); }
- (void)setMatchPath:(NSString *)value { Stop(__func__); }
- (NSArray *)matchDomains { Stop(__func__); }
- (void)setMatchDomains:(NSArray *)value { Stop(__func__); }
- (NSArray<NEAppRule *> *)matchTools { Stop(__func__); }
- (void)setMatchTools:(NSArray<NEAppRule *> *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEDNSOverHTTPSSettings
- (NSURL *)serverURL { Stop(__func__); }
- (void)setServerURL:(NSURL *)value { Stop(__func__); }
- (NSData *)identityReference { Stop(__func__); }
- (void)setIdentityReference:(NSData *)value { Stop(__func__); }
@end

@implementation NEDNSOverTLSSettings
- (NSString *)serverName { Stop(__func__); }
- (void)setServerName:(NSString *)value { Stop(__func__); }
- (NSData *)identityReference { Stop(__func__); }
- (void)setIdentityReference:(NSData *)value { Stop(__func__); }
@end

@implementation NEDNSProxyManager
+ (nonnull NEDNSProxyManager *)sharedManager { Stop(__func__); }
- (void)loadFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)removeFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveToPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
- (void)setLocalizedDescription:(NSString *)value { Stop(__func__); }
- (NEDNSProxyProviderProtocol *)providerProtocol { Stop(__func__); }
- (void)setProviderProtocol:(NEDNSProxyProviderProtocol *)value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
@end

@implementation NEDNSProxyProvider
- (void)startProxyWithOptions:(nullable NSDictionary<NSString *,id> *)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)stopProxyWithReason:(NEProviderStopReason)reason completionHandler:(nonnull void (^)(void))completionHandler { Stop(__func__); }
- (void)cancelProxyWithError:(nullable NSError *)error { Stop(__func__); }
- (BOOL)handleNewFlow:(nonnull NEAppProxyFlow *)flow { Stop(__func__); }
- (BOOL)handleNewUDPFlow:(nonnull NEAppProxyUDPFlow *)flow initialRemoteFlowEndpoint:(nonnull nw_endpoint_t)remoteEndpoint { Stop(__func__); }
- (BOOL)handleNewUDPFlow:(nonnull NEAppProxyUDPFlow *)flow initialRemoteEndpoint:(nonnull NWEndpoint *)remoteEndpoint { Stop(__func__); }
- (NSArray<NEDNSSettings *> *)systemDNSSettings { Stop(__func__); }
@end

@implementation NEDNSProxyProviderProtocol
- (NSDictionary<NSString *,id> *)providerConfiguration { Stop(__func__); }
- (void)setProviderConfiguration:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (NSString *)providerBundleIdentifier { Stop(__func__); }
- (void)setProviderBundleIdentifier:(NSString *)value { Stop(__func__); }
@end

@implementation NEDNSSettings
- (NEDNSProtocol)dnsProtocol { Stop(__func__); }
- (nonnull instancetype)initWithServers:(nonnull NSArray<NSString *> *)servers { Stop(__func__); }
- (NSArray<NSString *> *)servers { Stop(__func__); }
- (NSArray<NSString *> *)searchDomains { Stop(__func__); }
- (void)setSearchDomains:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)domainName { Stop(__func__); }
- (void)setDomainName:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)matchDomains { Stop(__func__); }
- (void)setMatchDomains:(NSArray<NSString *> *)value { Stop(__func__); }
- (BOOL)matchDomainsNoSearch { Stop(__func__); }
- (void)setMatchDomainsNoSearch:(BOOL)value { Stop(__func__); }
- (BOOL)allowFailover { Stop(__func__); }
- (void)setAllowFailover:(BOOL)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEDNSSettingsManager
+ (nonnull NEDNSSettingsManager *)sharedManager { Stop(__func__); }
- (void)loadFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)removeFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveToPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
- (void)setLocalizedDescription:(NSString *)value { Stop(__func__); }
- (NEDNSSettings *)dnsSettings { Stop(__func__); }
- (void)setDnsSettings:(NEDNSSettings *)value { Stop(__func__); }
- (NSArray<NEOnDemandRule *> *)onDemandRules { Stop(__func__); }
- (void)setOnDemandRules:(NSArray<NEOnDemandRule *> *)value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
@end

@implementation NEEthernetTunnelNetworkSettings
- (nonnull instancetype)initWithTunnelRemoteAddress:(nonnull NSString *)address ethernetAddress:(nonnull NSString *)ethernetAddress mtu:(NSInteger)mtu { Stop(__func__); }
- (NSString *)ethernetAddress { Stop(__func__); }
@end

@implementation NEEthernetTunnelProvider
@end

@implementation NEEvaluateConnectionRule
- (nonnull instancetype)initWithMatchDomains:(nonnull NSArray<NSString *> *)domains andAction:(NEEvaluateConnectionRuleAction)action { Stop(__func__); }
- (NEEvaluateConnectionRuleAction)action { Stop(__func__); }
- (NSArray<NSString *> *)matchDomains { Stop(__func__); }
- (NSArray<NSString *> *)useDNSServers { Stop(__func__); }
- (void)setUseDNSServers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSURL *)probeURL { Stop(__func__); }
- (void)setProbeURL:(NSURL *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEFilterDataProvider
- (nonnull NEFilterNewFlowVerdict *)handleNewFlow:(nonnull NEFilterFlow *)flow { Stop(__func__); }
- (nonnull NEFilterDataVerdict *)handleInboundDataFromFlow:(nonnull NEFilterFlow *)flow readBytesStartOffset:(NSUInteger)offset readBytes:(nonnull NSData *)readBytes { Stop(__func__); }
- (nonnull NEFilterDataVerdict *)handleOutboundDataFromFlow:(nonnull NEFilterFlow *)flow readBytesStartOffset:(NSUInteger)offset readBytes:(nonnull NSData *)readBytes { Stop(__func__); }
- (nonnull NEFilterDataVerdict *)handleInboundDataCompleteForFlow:(nonnull NEFilterFlow *)flow { Stop(__func__); }
- (nonnull NEFilterDataVerdict *)handleOutboundDataCompleteForFlow:(nonnull NEFilterFlow *)flow { Stop(__func__); }
- (void)applySettings:(nullable NEFilterSettings *)settings completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)resumeFlow:(nonnull NEFilterFlow *)flow withVerdict:(nonnull NEFilterVerdict *)verdict { Stop(__func__); }
- (void)updateFlow:(nonnull NEFilterSocketFlow *)flow usingVerdict:(nonnull NEFilterDataVerdict *)verdict forDirection:(NETrafficDirection)direction { Stop(__func__); }
@end

@implementation NEFilterDataVerdict
- (NEFilterReportFrequency)statisticsReportFrequency { Stop(__func__); }
- (void)setStatisticsReportFrequency:(NEFilterReportFrequency)value { Stop(__func__); }
+ (nonnull NEFilterDataVerdict *)allowVerdict { Stop(__func__); }
+ (nonnull NEFilterDataVerdict *)dropVerdict { Stop(__func__); }
+ (nonnull NEFilterDataVerdict *)dataVerdictWithPassBytes:(NSUInteger)passBytes peekBytes:(NSUInteger)peekBytes { Stop(__func__); }
+ (nonnull NEFilterDataVerdict *)pauseVerdict { Stop(__func__); }
@end

@implementation NEFilterFlow
- (NSURL *)URL { Stop(__func__); }
- (NETrafficDirection)direction { Stop(__func__); }
- (NSData *)sourceAppAuditToken { Stop(__func__); }
- (NSData *)sourceProcessAuditToken { Stop(__func__); }
- (NSUUID *)identifier { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEFilterManager
+ (nonnull NEFilterManager *)sharedManager { Stop(__func__); }
- (void)loadFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)removeFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveToPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
- (void)setLocalizedDescription:(NSString *)value { Stop(__func__); }
- (NEFilterProviderConfiguration *)providerConfiguration { Stop(__func__); }
- (void)setProviderConfiguration:(NEFilterProviderConfiguration *)value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (NEFilterManagerGrade)grade { Stop(__func__); }
- (void)setGrade:(NEFilterManagerGrade)value { Stop(__func__); }
- (BOOL)disableEncryptedDNSSettings { Stop(__func__); }
- (void)setDisableEncryptedDNSSettings:(BOOL)value { Stop(__func__); }
@end

@implementation NEFilterNewFlowVerdict
- (NEFilterReportFrequency)statisticsReportFrequency { Stop(__func__); }
- (void)setStatisticsReportFrequency:(NEFilterReportFrequency)value { Stop(__func__); }
+ (nonnull NEFilterNewFlowVerdict *)allowVerdict { Stop(__func__); }
+ (nonnull NEFilterNewFlowVerdict *)dropVerdict { Stop(__func__); }
+ (nonnull NEFilterNewFlowVerdict *)filterDataVerdictWithFilterInbound:(BOOL)filterInbound peekInboundBytes:(NSUInteger)peekInboundBytes filterOutbound:(BOOL)filterOutbound peekOutboundBytes:(NSUInteger)peekOutboundBytes { Stop(__func__); }
+ (nonnull NEFilterNewFlowVerdict *)pauseVerdict { Stop(__func__); }
@end

@implementation NEFilterPacketContext
@end

@implementation NEFilterPacketProvider
- (NEFilterPacketHandler)packetHandler { Stop(__func__); }
- (void)setPacketHandler:(NEFilterPacketHandler)value { Stop(__func__); }
- (nonnull NEPacket *)delayCurrentPacket:(nonnull NEFilterPacketContext *)context { Stop(__func__); }
- (void)allowPacket:(nonnull NEPacket *)packet { Stop(__func__); }
@end

@implementation NEFilterProvider
- (void)startFilterWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)stopFilterWithReason:(NEProviderStopReason)reason completionHandler:(nonnull void (^)(void))completionHandler { Stop(__func__); }
- (NEFilterProviderConfiguration *)filterConfiguration { Stop(__func__); }
- (void)handleReport:(nonnull NEFilterReport *)report { Stop(__func__); }
@end

@implementation NEFilterProviderConfiguration
- (BOOL)filterBrowsers { Stop(__func__); }
- (void)setFilterBrowsers:(BOOL)value { Stop(__func__); }
- (BOOL)filterSockets { Stop(__func__); }
- (void)setFilterSockets:(BOOL)value { Stop(__func__); }
- (BOOL)filterPackets { Stop(__func__); }
- (void)setFilterPackets:(BOOL)value { Stop(__func__); }
- (NSDictionary<NSString *,id> *)vendorConfiguration { Stop(__func__); }
- (void)setVendorConfiguration:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (NSString *)serverAddress { Stop(__func__); }
- (void)setServerAddress:(NSString *)value { Stop(__func__); }
- (NSString *)username { Stop(__func__); }
- (void)setUsername:(NSString *)value { Stop(__func__); }
- (NSString *)organization { Stop(__func__); }
- (void)setOrganization:(NSString *)value { Stop(__func__); }
- (NSData *)passwordReference { Stop(__func__); }
- (void)setPasswordReference:(NSData *)value { Stop(__func__); }
- (NSData *)identityReference { Stop(__func__); }
- (void)setIdentityReference:(NSData *)value { Stop(__func__); }
- (NSString *)filterDataProviderBundleIdentifier { Stop(__func__); }
- (void)setFilterDataProviderBundleIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)filterPacketProviderBundleIdentifier { Stop(__func__); }
- (void)setFilterPacketProviderBundleIdentifier:(NSString *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEFilterReport
- (NEFilterFlow *)flow { Stop(__func__); }
- (NEFilterAction)action { Stop(__func__); }
- (NEFilterReportEvent)event { Stop(__func__); }
- (NSUInteger)bytesInboundCount { Stop(__func__); }
- (NSUInteger)bytesOutboundCount { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEFilterRule
- (nonnull instancetype)initWithNetworkRule:(nonnull NENetworkRule *)networkRule action:(NEFilterAction)action { Stop(__func__); }
- (NENetworkRule *)networkRule { Stop(__func__); }
- (NEFilterAction)action { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEFilterSettings
- (nonnull instancetype)initWithRules:(nonnull NSArray<NEFilterRule *> *)rules defaultAction:(NEFilterAction)defaultAction { Stop(__func__); }
- (NSArray<NEFilterRule *> *)rules { Stop(__func__); }
- (NEFilterAction)defaultAction { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEFilterSocketFlow
- (nw_endpoint_t)remoteFlowEndpoint { Stop(__func__); }
- (NWEndpoint *)remoteEndpoint { Stop(__func__); }
- (NSString *)remoteHostname { Stop(__func__); }
- (nw_endpoint_t)localFlowEndpoint { Stop(__func__); }
- (NWEndpoint *)localEndpoint { Stop(__func__); }
- (int)socketFamily { Stop(__func__); }
- (int)socketType { Stop(__func__); }
- (int)socketProtocol { Stop(__func__); }
@end

@implementation NEFilterVerdict
- (BOOL)shouldReport { Stop(__func__); }
- (void)setShouldReport:(BOOL)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEFlowMetaData
- (NSData *)sourceAppUniqueIdentifier { Stop(__func__); }
- (NSString *)sourceAppSigningIdentifier { Stop(__func__); }
- (NSData *)sourceAppAuditToken { Stop(__func__); }
- (NSUUID *)filterFlowIdentifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation NEIPv4Route
- (nonnull instancetype)initWithDestinationAddress:(nonnull NSString *)address subnetMask:(nonnull NSString *)subnetMask { Stop(__func__); }
- (NSString *)destinationAddress { Stop(__func__); }
- (NSString *)destinationSubnetMask { Stop(__func__); }
- (NSString *)gatewayAddress { Stop(__func__); }
- (void)setGatewayAddress:(NSString *)value { Stop(__func__); }
+ (nonnull NEIPv4Route *const)defaultRoute { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEIPv4Settings
- (nonnull instancetype)initWithAddresses:(nonnull NSArray<NSString *> *)addresses subnetMasks:(nonnull NSArray<NSString *> *)subnetMasks { Stop(__func__); }
- (NSArray<NSString *> *)addresses { Stop(__func__); }
- (NSArray<NSString *> *)subnetMasks { Stop(__func__); }
- (NSString *)router { Stop(__func__); }
- (void)setRouter:(NSString *)value { Stop(__func__); }
- (NSArray<NEIPv4Route *> *)includedRoutes { Stop(__func__); }
- (void)setIncludedRoutes:(NSArray<NEIPv4Route *> *)value { Stop(__func__); }
- (NSArray<NEIPv4Route *> *)excludedRoutes { Stop(__func__); }
- (void)setExcludedRoutes:(NSArray<NEIPv4Route *> *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEIPv6Route
- (nonnull instancetype)initWithDestinationAddress:(nonnull NSString *)address networkPrefixLength:(nonnull NSNumber *)networkPrefixLength { Stop(__func__); }
- (NSString *)destinationAddress { Stop(__func__); }
- (NSNumber *)destinationNetworkPrefixLength { Stop(__func__); }
- (NSString *)gatewayAddress { Stop(__func__); }
- (void)setGatewayAddress:(NSString *)value { Stop(__func__); }
+ (nonnull NEIPv6Route *const)defaultRoute { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEIPv6Settings
- (nonnull instancetype)initWithAddresses:(nonnull NSArray<NSString *> *)addresses networkPrefixLengths:(nonnull NSArray<NSNumber *> *)networkPrefixLengths { Stop(__func__); }
- (NSArray<NSString *> *)addresses { Stop(__func__); }
- (NSArray<NSNumber *> *)networkPrefixLengths { Stop(__func__); }
- (NSArray<NEIPv6Route *> *)includedRoutes { Stop(__func__); }
- (void)setIncludedRoutes:(NSArray<NEIPv6Route *> *)value { Stop(__func__); }
- (NSArray<NEIPv6Route *> *)excludedRoutes { Stop(__func__); }
- (void)setExcludedRoutes:(NSArray<NEIPv6Route *> *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NENetworkRule
- (nonnull instancetype)initWithDestinationNetworkEndpoint:(nonnull nw_endpoint_t)networkEndpoint prefix:(NSUInteger)destinationPrefix protocol:(NENetworkRuleProtocol)protocol { Stop(__func__); }
- (nonnull instancetype)initWithDestinationNetwork:(nonnull NWHostEndpoint *)networkEndpoint prefix:(NSUInteger)destinationPrefix protocol:(NENetworkRuleProtocol)protocol { Stop(__func__); }
- (nonnull instancetype)initWithDestinationHostEndpoint:(nonnull nw_endpoint_t)hostEndpoint protocol:(NENetworkRuleProtocol)protocol { Stop(__func__); }
- (nonnull instancetype)initWithDestinationHost:(nonnull NWHostEndpoint *)hostEndpoint protocol:(NENetworkRuleProtocol)protocol { Stop(__func__); }
- (nonnull instancetype)initWithRemoteNetworkEndpoint:(nullable nw_endpoint_t)remoteNetwork remotePrefix:(NSUInteger)remotePrefix localNetworkEndpoint:(nullable nw_endpoint_t)localNetwork localPrefix:(NSUInteger)localPrefix protocol:(NENetworkRuleProtocol)protocol direction:(NETrafficDirection)direction { Stop(__func__); }
- (nonnull instancetype)initWithRemoteNetwork:(nullable NWHostEndpoint *)remoteNetwork remotePrefix:(NSUInteger)remotePrefix localNetwork:(nullable NWHostEndpoint *)localNetwork localPrefix:(NSUInteger)localPrefix protocol:(NENetworkRuleProtocol)protocol direction:(NETrafficDirection)direction { Stop(__func__); }
- (nw_endpoint_t)matchRemoteHostOrNetworkEndpoint { Stop(__func__); }
- (NWHostEndpoint *)matchRemoteEndpoint { Stop(__func__); }
- (NSUInteger)matchRemotePrefix { Stop(__func__); }
- (nw_endpoint_t)matchLocalNetworkEndpoint { Stop(__func__); }
- (NWHostEndpoint *)matchLocalNetwork { Stop(__func__); }
- (NSUInteger)matchLocalPrefix { Stop(__func__); }
- (NENetworkRuleProtocol)matchProtocol { Stop(__func__); }
- (NETrafficDirection)matchDirection { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEOnDemandRule
- (NEOnDemandRuleAction)action { Stop(__func__); }
- (NSArray<NSString *> *)DNSSearchDomainMatch { Stop(__func__); }
- (void)setDNSSearchDomainMatch:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)DNSServerAddressMatch { Stop(__func__); }
- (void)setDNSServerAddressMatch:(NSArray<NSString *> *)value { Stop(__func__); }
- (NEOnDemandRuleInterfaceType)interfaceTypeMatch { Stop(__func__); }
- (void)setInterfaceTypeMatch:(NEOnDemandRuleInterfaceType)value { Stop(__func__); }
- (NSArray<NSString *> *)SSIDMatch { Stop(__func__); }
- (void)setSSIDMatch:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSURL *)probeURL { Stop(__func__); }
- (void)setProbeURL:(NSURL *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEOnDemandRuleConnect
@end

@implementation NEOnDemandRuleDisconnect
@end

@implementation NEOnDemandRuleEvaluateConnection
- (NSArray<NEEvaluateConnectionRule *> *)connectionRules { Stop(__func__); }
- (void)setConnectionRules:(NSArray<NEEvaluateConnectionRule *> *)value { Stop(__func__); }
@end

@implementation NEOnDemandRuleIgnore
@end

@implementation NEPacket
- (nonnull instancetype)initWithData:(nonnull NSData *)data protocolFamily:(sa_family_t)protocolFamily { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (sa_family_t)protocolFamily { Stop(__func__); }
- (NETrafficDirection)direction { Stop(__func__); }
- (NEFlowMetaData *)metadata { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation NEPacketTunnelFlow
- (void)readPacketsWithCompletionHandler:(nonnull void (^)(NSArray<NSData *> * _Nonnull __strong, NSArray<NSNumber *> * _Nonnull))completionHandler { Stop(__func__); }
- (BOOL)writePackets:(nonnull NSArray<NSData *> *)packets withProtocols:(nonnull NSArray<NSNumber *> *)protocols { Stop(__func__); }
- (void)readPacketObjectsWithCompletionHandler:(nonnull void (^)(NSArray<NEPacket *> * _Nonnull))completionHandler { Stop(__func__); }
- (BOOL)writePacketObjects:(nonnull NSArray<NEPacket *> *)packets { Stop(__func__); }
@end

@implementation NEPacketTunnelNetworkSettings
- (NEIPv4Settings *)IPv4Settings { Stop(__func__); }
- (void)setIPv4Settings:(NEIPv4Settings *)value { Stop(__func__); }
- (NEIPv6Settings *)IPv6Settings { Stop(__func__); }
- (void)setIPv6Settings:(NEIPv6Settings *)value { Stop(__func__); }
- (NSNumber *)tunnelOverheadBytes { Stop(__func__); }
- (void)setTunnelOverheadBytes:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)MTU { Stop(__func__); }
- (void)setMTU:(NSNumber *)value { Stop(__func__); }
@end

@implementation NEPacketTunnelProvider
- (void)startTunnelWithOptions:(nullable NSDictionary<NSString *,NSObject *> *)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)stopTunnelWithReason:(NEProviderStopReason)reason completionHandler:(nonnull void (^)(void))completionHandler { Stop(__func__); }
- (void)cancelTunnelWithError:(nullable NSError *)error { Stop(__func__); }
- (NEPacketTunnelFlow *)packetFlow { Stop(__func__); }
- (nw_interface_t)virtualInterface { Stop(__func__); }
- (nonnull NWTCPConnection *)createTCPConnectionThroughTunnelToEndpoint:(nonnull NWEndpoint *)remoteEndpoint enableTLS:(BOOL)enableTLS TLSParameters:(nullable NWTLSParameters *)TLSParameters delegate:(nullable id)delegate { Stop(__func__); }
- (nonnull NWUDPSession *)createUDPSessionThroughTunnelToEndpoint:(nonnull NWEndpoint *)remoteEndpoint fromEndpoint:(nullable NWHostEndpoint *)localEndpoint { Stop(__func__); }
@end

@implementation NEProvider
- (void)sleepWithCompletionHandler:(nonnull void (^)(void))completionHandler { Stop(__func__); }
- (void)wake { Stop(__func__); }
- (nonnull NWTCPConnection *)createTCPConnectionToEndpoint:(nonnull NWEndpoint *)remoteEndpoint enableTLS:(BOOL)enableTLS TLSParameters:(nullable NWTLSParameters *)TLSParameters delegate:(nullable id)delegate { Stop(__func__); }
- (nonnull NWUDPSession *)createUDPSessionToEndpoint:(nonnull NWEndpoint *)remoteEndpoint fromEndpoint:(nullable NWHostEndpoint *)localEndpoint { Stop(__func__); }
- (void)displayMessage:(nonnull NSString *)message completionHandler:(nonnull void (^)(BOOL))completionHandler { Stop(__func__); }
+ (void)startSystemExtensionMode { Stop(__func__); }
- (NWPath *)defaultPath { Stop(__func__); }
@end

@implementation NEProxyServer
- (nonnull instancetype)initWithAddress:(nonnull NSString *)address port:(NSInteger)port { Stop(__func__); }
- (NSString *)address { Stop(__func__); }
- (NSInteger)port { Stop(__func__); }
- (BOOL)authenticationRequired { Stop(__func__); }
- (void)setAuthenticationRequired:(BOOL)value { Stop(__func__); }
- (NSString *)username { Stop(__func__); }
- (void)setUsername:(NSString *)value { Stop(__func__); }
- (NSString *)password { Stop(__func__); }
- (void)setPassword:(NSString *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEProxySettings
- (BOOL)autoProxyConfigurationEnabled { Stop(__func__); }
- (void)setAutoProxyConfigurationEnabled:(BOOL)value { Stop(__func__); }
- (NSURL *)proxyAutoConfigurationURL { Stop(__func__); }
- (void)setProxyAutoConfigurationURL:(NSURL *)value { Stop(__func__); }
- (NSString *)proxyAutoConfigurationJavaScript { Stop(__func__); }
- (void)setProxyAutoConfigurationJavaScript:(NSString *)value { Stop(__func__); }
- (BOOL)HTTPEnabled { Stop(__func__); }
- (void)setHTTPEnabled:(BOOL)value { Stop(__func__); }
- (NEProxyServer *)HTTPServer { Stop(__func__); }
- (void)setHTTPServer:(NEProxyServer *)value { Stop(__func__); }
- (BOOL)HTTPSEnabled { Stop(__func__); }
- (void)setHTTPSEnabled:(BOOL)value { Stop(__func__); }
- (NEProxyServer *)HTTPSServer { Stop(__func__); }
- (void)setHTTPSServer:(NEProxyServer *)value { Stop(__func__); }
- (BOOL)excludeSimpleHostnames { Stop(__func__); }
- (void)setExcludeSimpleHostnames:(BOOL)value { Stop(__func__); }
- (NSArray<NSString *> *)exceptionList { Stop(__func__); }
- (void)setExceptionList:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)matchDomains { Stop(__func__); }
- (void)setMatchDomains:(NSArray<NSString *> *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NERelay
- (NSURL *)HTTP3RelayURL { Stop(__func__); }
- (void)setHTTP3RelayURL:(NSURL *)value { Stop(__func__); }
- (NSURL *)HTTP2RelayURL { Stop(__func__); }
- (void)setHTTP2RelayURL:(NSURL *)value { Stop(__func__); }
- (NSURL *)dnsOverHTTPSURL { Stop(__func__); }
- (void)setDnsOverHTTPSURL:(NSURL *)value { Stop(__func__); }
- (NSString *)syntheticDNSAnswerIPv4Prefix { Stop(__func__); }
- (void)setSyntheticDNSAnswerIPv4Prefix:(NSString *)value { Stop(__func__); }
- (NSString *)syntheticDNSAnswerIPv6Prefix { Stop(__func__); }
- (void)setSyntheticDNSAnswerIPv6Prefix:(NSString *)value { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)additionalHTTPHeaderFields { Stop(__func__); }
- (void)setAdditionalHTTPHeaderFields:(NSDictionary<NSString *,NSString *> *)value { Stop(__func__); }
- (NSArray<NSData *> *)rawPublicKeys { Stop(__func__); }
- (void)setRawPublicKeys:(NSArray<NSData *> *)value { Stop(__func__); }
- (NSData *)identityData { Stop(__func__); }
- (void)setIdentityData:(NSData *)value { Stop(__func__); }
- (NSString *)identityDataPassword { Stop(__func__); }
- (void)setIdentityDataPassword:(NSString *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation NERelayManager
+ (nonnull NERelayManager *)sharedManager { Stop(__func__); }
- (void)loadFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)removeFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveToPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)getLastClientErrors:(NSTimeInterval)seconds completionHandler:(nonnull void (^)(NSArray<NSError *> * _Nullable))completionHandler { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
- (void)setLocalizedDescription:(NSString *)value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isUIToggleEnabled { Stop(__func__); }
- (void)setUIToggleEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isDNSFailoverAllowed { Stop(__func__); }
- (void)setAllowDNSFailover:(BOOL)value { Stop(__func__); }
- (NSArray<NERelay *> *)relays { Stop(__func__); }
- (void)setRelays:(NSArray<NERelay *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)matchDomains { Stop(__func__); }
- (void)setMatchDomains:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)matchFQDNs { Stop(__func__); }
- (void)setMatchFQDNs:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)excludedDomains { Stop(__func__); }
- (void)setExcludedDomains:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)excludedFQDNs { Stop(__func__); }
- (void)setExcludedFQDNs:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NEOnDemandRule *> *)onDemandRules { Stop(__func__); }
- (void)setOnDemandRules:(NSArray<NEOnDemandRule *> *)value { Stop(__func__); }
+ (void)loadAllManagersFromPreferencesWithCompletionHandler:(nonnull void (^)(NSArray<NERelayManager *> * _Nonnull __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation NETransparentProxyManager
+ (void)loadAllFromPreferencesWithCompletionHandler:(nonnull void (^)(NSArray<NETransparentProxyManager *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation NETransparentProxyNetworkSettings
- (NSArray<NENetworkRule *> *)includedNetworkRules { Stop(__func__); }
- (void)setIncludedNetworkRules:(NSArray<NENetworkRule *> *)value { Stop(__func__); }
- (NSArray<NENetworkRule *> *)excludedNetworkRules { Stop(__func__); }
- (void)setExcludedNetworkRules:(NSArray<NENetworkRule *> *)value { Stop(__func__); }
@end

@implementation NETransparentProxyProvider
@end

@implementation NETunnelNetworkSettings
- (nonnull instancetype)initWithTunnelRemoteAddress:(nonnull NSString *)address { Stop(__func__); }
- (NSString *)tunnelRemoteAddress { Stop(__func__); }
- (NEDNSSettings *)DNSSettings { Stop(__func__); }
- (void)setDNSSettings:(NEDNSSettings *)value { Stop(__func__); }
- (NEProxySettings *)proxySettings { Stop(__func__); }
- (void)setProxySettings:(NEProxySettings *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NETunnelProvider
- (void)handleAppMessage:(nonnull NSData *)messageData completionHandler:(nullable void (^)(NSData * _Nullable))completionHandler { Stop(__func__); }
- (void)setTunnelNetworkSettings:(nullable NETunnelNetworkSettings *)tunnelNetworkSettings completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (NEVPNProtocol *)protocolConfiguration { Stop(__func__); }
- (NSArray<NEAppRule *> *)appRules { Stop(__func__); }
- (NETunnelProviderRoutingMethod)routingMethod { Stop(__func__); }
- (BOOL)reasserting { Stop(__func__); }
- (void)setReasserting:(BOOL)value { Stop(__func__); }
@end

@implementation NETunnelProviderManager
+ (void)loadAllFromPreferencesWithCompletionHandler:(nonnull void (^)(NSArray<NETunnelProviderManager *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (nonnull instancetype)forPerAppVPN { Stop(__func__); }
- (nullable NSArray<NEAppRule *> *)copyAppRules { Stop(__func__); }
- (NETunnelProviderRoutingMethod)routingMethod { Stop(__func__); }
- (NSArray<NSString *> *)safariDomains { Stop(__func__); }
- (void)setSafariDomains:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)mailDomains { Stop(__func__); }
- (void)setMailDomains:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)calendarDomains { Stop(__func__); }
- (void)setCalendarDomains:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)contactsDomains { Stop(__func__); }
- (void)setContactsDomains:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NEAppRule *> *)appRules { Stop(__func__); }
- (void)setAppRules:(NSArray<NEAppRule *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)excludedDomains { Stop(__func__); }
- (void)setExcludedDomains:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)associatedDomains { Stop(__func__); }
- (void)setAssociatedDomains:(NSArray<NSString *> *)value { Stop(__func__); }
@end

@implementation NETunnelProviderProtocol
- (NSDictionary<NSString *,id> *)providerConfiguration { Stop(__func__); }
- (void)setProviderConfiguration:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (NSString *)providerBundleIdentifier { Stop(__func__); }
- (void)setProviderBundleIdentifier:(NSString *)value { Stop(__func__); }
@end

@implementation NETunnelProviderSession
- (BOOL)startTunnelWithOptions:(nullable NSDictionary<NSString *,id> *)options andReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)stopTunnel { Stop(__func__); }
- (BOOL)sendProviderMessage:(nonnull NSData *)messageData returnError:(NSError * _Nullable * _Nullable)error responseHandler:(nullable void (^)(NSData * _Nullable))responseHandler { Stop(__func__); }
@end

@implementation NEURLFilter
+ (void)verdictForURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NEURLFilterVerdict))completionHandler { Stop(__func__); }
@end

@implementation NEVPNConnection
- (BOOL)startVPNTunnelAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)startVPNTunnelWithOptions:(nullable NSDictionary<NSString *,NSObject *> *)options andReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)stopVPNTunnel { Stop(__func__); }
- (void)fetchLastDisconnectErrorWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))handler { Stop(__func__); }
- (NEVPNStatus)status { Stop(__func__); }
- (NSDate *)connectedDate { Stop(__func__); }
- (NEVPNManager *)manager { Stop(__func__); }
@end

@implementation NEVPNIKEv2PPKConfiguration
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier keychainReference:(nonnull NSData *)keychainReference { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSData *)keychainReference { Stop(__func__); }
- (BOOL)isMandatory { Stop(__func__); }
- (void)setIsMandatory:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEVPNIKEv2SecurityAssociationParameters
- (NEVPNIKEv2EncryptionAlgorithm)encryptionAlgorithm { Stop(__func__); }
- (void)setEncryptionAlgorithm:(NEVPNIKEv2EncryptionAlgorithm)value { Stop(__func__); }
- (NEVPNIKEv2IntegrityAlgorithm)integrityAlgorithm { Stop(__func__); }
- (void)setIntegrityAlgorithm:(NEVPNIKEv2IntegrityAlgorithm)value { Stop(__func__); }
- (NEVPNIKEv2DiffieHellmanGroup)diffieHellmanGroup { Stop(__func__); }
- (void)setDiffieHellmanGroup:(NEVPNIKEv2DiffieHellmanGroup)value { Stop(__func__); }
- (NSArray<NSNumber *> *)postQuantumKeyExchangeMethods { Stop(__func__); }
- (void)setPostQuantumKeyExchangeMethods:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (int32_t)lifetimeMinutes { Stop(__func__); }
- (void)setLifetimeMinutes:(int32_t)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation NEVPNManager
+ (nonnull NEVPNManager *)sharedManager { Stop(__func__); }
- (void)loadFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)removeFromPreferencesWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveToPreferencesWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)setAuthorization:(nonnull AuthorizationRef)authorization { Stop(__func__); }
- (NSArray<NEOnDemandRule *> *)onDemandRules { Stop(__func__); }
- (void)setOnDemandRules:(NSArray<NEOnDemandRule *> *)value { Stop(__func__); }
- (BOOL)isOnDemandEnabled { Stop(__func__); }
- (void)setOnDemandEnabled:(BOOL)value { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
- (void)setLocalizedDescription:(NSString *)value { Stop(__func__); }
- (NEVPNProtocol *)protocol { Stop(__func__); }
- (void)setProtocol:(NEVPNProtocol *)value { Stop(__func__); }
- (NEVPNProtocol *)protocolConfiguration { Stop(__func__); }
- (void)setProtocolConfiguration:(NEVPNProtocol *)value { Stop(__func__); }
- (NEVPNConnection *)connection { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
@end

@implementation NEVPNProtocol
- (NSString *)serverAddress { Stop(__func__); }
- (void)setServerAddress:(NSString *)value { Stop(__func__); }
- (NSString *)username { Stop(__func__); }
- (void)setUsername:(NSString *)value { Stop(__func__); }
- (NSData *)passwordReference { Stop(__func__); }
- (void)setPasswordReference:(NSData *)value { Stop(__func__); }
- (NSData *)identityReference { Stop(__func__); }
- (void)setIdentityReference:(NSData *)value { Stop(__func__); }
- (NSData *)identityData { Stop(__func__); }
- (void)setIdentityData:(NSData *)value { Stop(__func__); }
- (NSString *)identityDataPassword { Stop(__func__); }
- (void)setIdentityDataPassword:(NSString *)value { Stop(__func__); }
- (BOOL)disconnectOnSleep { Stop(__func__); }
- (void)setDisconnectOnSleep:(BOOL)value { Stop(__func__); }
- (NEProxySettings *)proxySettings { Stop(__func__); }
- (void)setProxySettings:(NEProxySettings *)value { Stop(__func__); }
- (BOOL)includeAllNetworks { Stop(__func__); }
- (void)setIncludeAllNetworks:(BOOL)value { Stop(__func__); }
- (BOOL)excludeLocalNetworks { Stop(__func__); }
- (void)setExcludeLocalNetworks:(BOOL)value { Stop(__func__); }
- (BOOL)excludeCellularServices { Stop(__func__); }
- (void)setExcludeCellularServices:(BOOL)value { Stop(__func__); }
- (BOOL)excludeAPNs { Stop(__func__); }
- (void)setExcludeAPNs:(BOOL)value { Stop(__func__); }
- (BOOL)excludeDeviceCommunication { Stop(__func__); }
- (void)setExcludeDeviceCommunication:(BOOL)value { Stop(__func__); }
- (BOOL)enforceRoutes { Stop(__func__); }
- (void)setEnforceRoutes:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation NEVPNProtocolIKEv2
- (NEVPNIKEv2DeadPeerDetectionRate)deadPeerDetectionRate { Stop(__func__); }
- (void)setDeadPeerDetectionRate:(NEVPNIKEv2DeadPeerDetectionRate)value { Stop(__func__); }
- (NSString *)serverCertificateIssuerCommonName { Stop(__func__); }
- (void)setServerCertificateIssuerCommonName:(NSString *)value { Stop(__func__); }
- (NSString *)serverCertificateCommonName { Stop(__func__); }
- (void)setServerCertificateCommonName:(NSString *)value { Stop(__func__); }
- (NEVPNIKEv2CertificateType)certificateType { Stop(__func__); }
- (void)setCertificateType:(NEVPNIKEv2CertificateType)value { Stop(__func__); }
- (BOOL)useConfigurationAttributeInternalIPSubnet { Stop(__func__); }
- (void)setUseConfigurationAttributeInternalIPSubnet:(BOOL)value { Stop(__func__); }
- (NEVPNIKEv2SecurityAssociationParameters *)IKESecurityAssociationParameters { Stop(__func__); }
- (NEVPNIKEv2SecurityAssociationParameters *)childSecurityAssociationParameters { Stop(__func__); }
- (BOOL)disableMOBIKE { Stop(__func__); }
- (void)setDisableMOBIKE:(BOOL)value { Stop(__func__); }
- (BOOL)disableRedirect { Stop(__func__); }
- (void)setDisableRedirect:(BOOL)value { Stop(__func__); }
- (BOOL)enablePFS { Stop(__func__); }
- (void)setEnablePFS:(BOOL)value { Stop(__func__); }
- (BOOL)allowPostQuantumKeyExchangeFallback { Stop(__func__); }
- (void)setAllowPostQuantumKeyExchangeFallback:(BOOL)value { Stop(__func__); }
- (BOOL)enableRevocationCheck { Stop(__func__); }
- (void)setEnableRevocationCheck:(BOOL)value { Stop(__func__); }
- (BOOL)strictRevocationCheck { Stop(__func__); }
- (void)setStrictRevocationCheck:(BOOL)value { Stop(__func__); }
- (NEVPNIKEv2TLSVersion)minimumTLSVersion { Stop(__func__); }
- (void)setMinimumTLSVersion:(NEVPNIKEv2TLSVersion)value { Stop(__func__); }
- (NEVPNIKEv2TLSVersion)maximumTLSVersion { Stop(__func__); }
- (void)setMaximumTLSVersion:(NEVPNIKEv2TLSVersion)value { Stop(__func__); }
- (NSUInteger)mtu { Stop(__func__); }
- (void)setMtu:(NSUInteger)value { Stop(__func__); }
- (NEVPNIKEv2PPKConfiguration *)ppkConfiguration { Stop(__func__); }
- (void)setPpkConfiguration:(NEVPNIKEv2PPKConfiguration *)value { Stop(__func__); }
@end

@implementation NEVPNProtocolIPSec
- (NEVPNIKEAuthenticationMethod)authenticationMethod { Stop(__func__); }
- (void)setAuthenticationMethod:(NEVPNIKEAuthenticationMethod)value { Stop(__func__); }
- (BOOL)useExtendedAuthentication { Stop(__func__); }
- (void)setUseExtendedAuthentication:(BOOL)value { Stop(__func__); }
- (NSData *)sharedSecretReference { Stop(__func__); }
- (void)setSharedSecretReference:(NSData *)value { Stop(__func__); }
- (NSString *)localIdentifier { Stop(__func__); }
- (void)setLocalIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)remoteIdentifier { Stop(__func__); }
- (void)setRemoteIdentifier:(NSString *)value { Stop(__func__); }
@end

@implementation NWTLSParameters
- (NSData *)TLSSessionID { Stop(__func__); }
- (void)setTLSSessionID:(NSData *)value { Stop(__func__); }
- (NSSet<NSNumber *> *)SSLCipherSuites { Stop(__func__); }
- (void)setSSLCipherSuites:(NSSet<NSNumber *> *)value { Stop(__func__); }
- (NSUInteger)minimumSSLProtocolVersion { Stop(__func__); }
- (void)setMinimumSSLProtocolVersion:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)maximumSSLProtocolVersion { Stop(__func__); }
- (void)setMaximumSSLProtocolVersion:(NSUInteger)value { Stop(__func__); }
@end
