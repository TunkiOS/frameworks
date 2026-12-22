// Placeholder bodies for what AudioVideoBridging declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AudioVideoBridging/AudioVideoBridging.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AudioVideoBridging: %s is not implemented\n", name);
    abort();
}


@implementation AVB17221ACMPInterface
- (AVBMACAddress *)multicastDestinationAddress { Stop(__func__); }
+ (nonnull AVB17221ACMPInterface *)ACMPInterfaceWithInterface:(nonnull AVBInterface *)anInterface { Stop(__func__); }
+ (nonnull AVB17221ACMPInterface *)ACMPInterfaceWithInterfaceNamed:(nonnull NSString *)anInterfaceName { Stop(__func__); }
- (BOOL)setHandler:(nonnull id<AVB17221ACMPClient>)handler forEntityID:(uint64_t)targetEntityID { Stop(__func__); }
- (void)removeHandlerForEntityID:(uint64_t)targetEntityID { Stop(__func__); }
- (BOOL)sendACMPResponseMessage:(nonnull AVB17221ACMPMessage *)message error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)sendACMPCommandMessage:(nonnull AVB17221ACMPMessage *)message completionHandler:(nonnull AVB17221ACMPInterfaceCompletion)completionHandler { Stop(__func__); }
@end

@implementation AVB17221ACMPMessage
- (AVB17221ACMPMessageType)messageType { Stop(__func__); }
- (void)setMessageType:(AVB17221ACMPMessageType)value { Stop(__func__); }
- (AVB17221ACMPStatusCode)status { Stop(__func__); }
- (void)setStatus:(AVB17221ACMPStatusCode)value { Stop(__func__); }
- (uint64_t)streamID { Stop(__func__); }
- (void)setStreamID:(uint64_t)value { Stop(__func__); }
- (uint64_t)controllerEntityID { Stop(__func__); }
- (void)setControllerEntityID:(uint64_t)value { Stop(__func__); }
- (uint64_t)talkerEntityID { Stop(__func__); }
- (void)setTalkerEntityID:(uint64_t)value { Stop(__func__); }
- (uint64_t)listenerEntityID { Stop(__func__); }
- (void)setListenerEntityID:(uint64_t)value { Stop(__func__); }
- (uint16_t)talkerUniqueID { Stop(__func__); }
- (void)setTalkerUniqueID:(uint16_t)value { Stop(__func__); }
- (uint16_t)listenerUniqueID { Stop(__func__); }
- (void)setListenerUniqueID:(uint16_t)value { Stop(__func__); }
- (AVBMACAddress *)destinationMAC { Stop(__func__); }
- (void)setDestinationMAC:(AVBMACAddress *)value { Stop(__func__); }
- (uint16_t)connectionCount { Stop(__func__); }
- (void)setConnectionCount:(uint16_t)value { Stop(__func__); }
- (uint16_t)sequenceID { Stop(__func__); }
- (void)setSequenceID:(uint16_t)value { Stop(__func__); }
- (AVB17221ACMPFlags)flags { Stop(__func__); }
- (void)setFlags:(AVB17221ACMPFlags)value { Stop(__func__); }
- (uint16_t)vlanID { Stop(__func__); }
- (void)setVlanID:(uint16_t)value { Stop(__func__); }
- (uint16_t)connectedListenersEntries { Stop(__func__); }
- (void)setConnectedListenersEntries:(uint16_t)value { Stop(__func__); }
- (_Bool)connectedListenersEntriesValid { Stop(__func__); }
- (void)setConnectedListenersEntriesValid:(_Bool)value { Stop(__func__); }
- (AVB17221ACMPIPFlag)ipFlags { Stop(__func__); }
- (void)setIpFlags:(AVB17221ACMPIPFlag)value { Stop(__func__); }
- (uint16_t)sourcePort { Stop(__func__); }
- (void)setSourcePort:(uint16_t)value { Stop(__func__); }
- (uint16_t)destinationPort { Stop(__func__); }
- (void)setDestinationPort:(uint16_t)value { Stop(__func__); }
- (AVBIPAddress *)sourceIPAddress { Stop(__func__); }
- (void)setSourceIPAddress:(AVBIPAddress *)value { Stop(__func__); }
- (AVBIPAddress *)destinationIPAddress { Stop(__func__); }
- (void)setDestinationIPAddress:(AVBIPAddress *)value { Stop(__func__); }
- (AVBMACAddress *)sourceMAC { Stop(__func__); }
- (void)setSourceMAC:(AVBMACAddress *)value { Stop(__func__); }
+ (nullable NSError *)errorForStatusCode:(AVB17221ACMPStatusCode)statusCode { Stop(__func__); }
- (nullable NSError *)errorForStatusCode { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVB17221AECPAEMMessage
- (AVB17221AEMCommandType)commandType { Stop(__func__); }
- (void)setCommandType:(AVB17221AEMCommandType)value { Stop(__func__); }
- (BOOL)isUnsolicited { Stop(__func__); }
- (void)setUnsolicited:(BOOL)value { Stop(__func__); }
- (BOOL)isControllerRequest { Stop(__func__); }
- (void)setControllerRequest:(BOOL)value { Stop(__func__); }
- (NSData *)commandSpecificData { Stop(__func__); }
- (void)setCommandSpecificData:(NSData *)value { Stop(__func__); }
+ (nonnull AVB17221AECPAEMMessage *)commandMessage { Stop(__func__); }
+ (nonnull AVB17221AECPAEMMessage *)responseMessage { Stop(__func__); }
+ (nonnull AVB17221AECPAEMMessage *)responseMessageFromCommandMessage:(nonnull AVB17221AECPAEMMessage *)commandMessage { Stop(__func__); }
@end

@implementation AVB17221AECPAVCMessage
- (NSData *)commandResponse { Stop(__func__); }
- (void)setCommandResponse:(NSData *)value { Stop(__func__); }
@end

@implementation AVB17221AECPAddressAccessMessage
- (NSArray<AVB17221AECPAddressAccessTLV *> *)tlvs { Stop(__func__); }
- (void)setTlvs:(NSArray<AVB17221AECPAddressAccessTLV *> *)value { Stop(__func__); }
+ (nonnull AVB17221AECPAddressAccessMessage *)commandMessage { Stop(__func__); }
+ (nonnull AVB17221AECPAddressAccessMessage *)responseMessage { Stop(__func__); }
@end

@implementation AVB17221AECPAddressAccessTLV
- (AVB17221AECPAddressAccessTLVMode)mode { Stop(__func__); }
- (void)setMode:(AVB17221AECPAddressAccessTLVMode)value { Stop(__func__); }
- (uint64_t)address { Stop(__func__); }
- (void)setAddress:(uint64_t)value { Stop(__func__); }
- (NSData *)memoryData { Stop(__func__); }
- (void)setMemoryData:(NSData *)value { Stop(__func__); }
@end

@implementation AVB17221AECPInterface
+ (nullable AVB17221AECPInterface *)AECPInterfaceWithInterface:(nonnull AVBInterface *)anInterface { Stop(__func__); }
+ (nullable AVB17221AECPInterface *)AECPInterfaceWithInterfaceNamed:(nonnull NSString *)anInterfaceName { Stop(__func__); }
- (BOOL)setCommandHandler:(nonnull id<AVB17221AECPClient>)handler forEntityID:(uint64_t)targetEntityID { Stop(__func__); }
- (void)removeCommandHandlerForEntityID:(uint64_t)targetEntityID { Stop(__func__); }
- (BOOL)setResponseHandler:(nonnull id<AVB17221AECPClient>)handler forControllerEntityID:(uint64_t)controllerEntityID { Stop(__func__); }
- (void)removeResponseHandlerForControllerEntityID:(uint64_t)controllerEntityID { Stop(__func__); }
- (BOOL)sendCommand:(nonnull AVB17221AECPMessage *)message toMACAddress:(nonnull AVBMACAddress *)destMAC completionHandler:(nonnull AVB17221AECPInterfaceCompletion)completionHandler { Stop(__func__); }
- (BOOL)sendResponse:(nonnull AVB17221AECPMessage *)message toMACAddress:(nonnull AVBMACAddress *)destMAC error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)sendVendorUniqueCommand:(nonnull AVB17221AECPVendorMessage *)message toMACAddress:(nonnull AVBMACAddress *)destMAC expectResponseWithinTimeout:(int64_t)timeout completionHandler:(nonnull AVB17221AECPInterfaceCompletion)completionHandler { Stop(__func__); }
@end

@implementation AVB17221AECPMessage
- (AVB17221AECPMessageType)messageType { Stop(__func__); }
- (void)setMessageType:(AVB17221AECPMessageType)value { Stop(__func__); }
- (AVB17221AECPStatusCode)status { Stop(__func__); }
- (void)setStatus:(AVB17221AECPStatusCode)value { Stop(__func__); }
- (uint64_t)targetEntityID { Stop(__func__); }
- (void)setTargetEntityID:(uint64_t)value { Stop(__func__); }
- (uint64_t)controllerEntityID { Stop(__func__); }
- (void)setControllerEntityID:(uint64_t)value { Stop(__func__); }
- (uint16_t)sequenceID { Stop(__func__); }
- (void)setSequenceID:(uint16_t)value { Stop(__func__); }
- (AVBMACAddress *)sourceMAC { Stop(__func__); }
- (void)setSourceMAC:(AVBMACAddress *)value { Stop(__func__); }
+ (nullable NSError *)errorForStatusCode:(AVB17221AECPStatusCode)statusCode { Stop(__func__); }
- (nullable NSError *)errorForStatusCode { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVB17221AECPVendorMessage
- (uint64_t)protocolID { Stop(__func__); }
- (void)setProtocolID:(uint64_t)value { Stop(__func__); }
- (NSData *)protocolSpecificData { Stop(__func__); }
- (void)setProtocolSpecificData:(NSData *)value { Stop(__func__); }
@end

@implementation AVB17221Entity
- (BOOL)isLocalEntity { Stop(__func__); }
- (void)setLocalEntity:(BOOL)value { Stop(__func__); }
- (uint8_t)timeToLive { Stop(__func__); }
- (void)setTimeToLive:(uint8_t)value { Stop(__func__); }
- (uint64_t)entityID { Stop(__func__); }
- (void)setEntityID:(uint64_t)value { Stop(__func__); }
- (uint64_t)entityModelID { Stop(__func__); }
- (void)setEntityModelID:(uint64_t)value { Stop(__func__); }
- (AVB17221ADPEntityCapabilities)entityCapabilities { Stop(__func__); }
- (void)setEntityCapabilities:(AVB17221ADPEntityCapabilities)value { Stop(__func__); }
- (uint16_t)talkerStreamSources { Stop(__func__); }
- (void)setTalkerStreamSources:(uint16_t)value { Stop(__func__); }
- (AVB17221ADPTalkerCapabilities)talkerCapabilities { Stop(__func__); }
- (void)setTalkerCapabilities:(AVB17221ADPTalkerCapabilities)value { Stop(__func__); }
- (uint16_t)listenerStreamSinks { Stop(__func__); }
- (void)setListenerStreamSinks:(uint16_t)value { Stop(__func__); }
- (AVB17221ADPListenerCapabilities)listenerCapabilities { Stop(__func__); }
- (void)setListenerCapabilities:(AVB17221ADPListenerCapabilities)value { Stop(__func__); }
- (AVB17221ADPControllerCapabilities)controllerCapabilities { Stop(__func__); }
- (void)setControllerCapabilities:(AVB17221ADPControllerCapabilities)value { Stop(__func__); }
- (uint32_t)availableIndex { Stop(__func__); }
- (void)setAvailableIndex:(uint32_t)value { Stop(__func__); }
- (uint64_t)gPTPGrandmasterID { Stop(__func__); }
- (void)setGPTPGrandmasterID:(uint64_t)value { Stop(__func__); }
- (uint8_t)gPTPDomainNumber { Stop(__func__); }
- (void)setGPTPDomainNumber:(uint8_t)value { Stop(__func__); }
- (uint16_t)identifyControlIndex { Stop(__func__); }
- (void)setIdentifyControlIndex:(uint16_t)value { Stop(__func__); }
- (uint16_t)interfaceIndex { Stop(__func__); }
- (void)setInterfaceIndex:(uint16_t)value { Stop(__func__); }
- (uint64_t)associationID { Stop(__func__); }
- (void)setAssociationID:(uint64_t)value { Stop(__func__); }
- (uint16_t)currentConfigurationIndex { Stop(__func__); }
- (void)setCurrentConfigurationIndex:(uint16_t)value { Stop(__func__); }
- (NSArray<AVBMACAddress *> *)macAddresses { Stop(__func__); }
- (void)setMacAddresses:(NSArray<AVBMACAddress *> *)value { Stop(__func__); }
- (AVB17221EntityDiscovery *)entityDiscovery { Stop(__func__); }
- (void)setEntityDiscovery:(AVB17221EntityDiscovery *)value { Stop(__func__); }
@end

@implementation AVB17221EntityDiscovery
- (NSString *)interfaceName { Stop(__func__); }
- (void)setInterfaceName:(NSString *)value { Stop(__func__); }
- (AVBInterface *)interface { Stop(__func__); }
- (id<AVB17221EntityDiscoveryDelegate>)discoveryDelegate { Stop(__func__); }
- (void)setDiscoveryDelegate:(id<AVB17221EntityDiscoveryDelegate>)value { Stop(__func__); }
- (nonnull instancetype)initWithInterfaceName:(nonnull NSString *)anInterfaceName { Stop(__func__); }
- (void)primeIterators { Stop(__func__); }
- (BOOL)discoverEntities { Stop(__func__); }
- (BOOL)discoverEntity:(uint64_t)entityID { Stop(__func__); }
- (BOOL)addLocalEntity:(nonnull AVB17221Entity *)anEntity error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)removeLocalEntity:(uint64_t)guid error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)changeEntityWithEntityID:(uint64_t)entityID toNewGPTPGrandmasterID:(uint64_t)gPTPGrandmasterID error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation AVB1722ControlInterface
- (NSString *)interfaceName { Stop(__func__); }
- (AVBInterface *)interface { Stop(__func__); }
- (nullable instancetype)initWithInterfaceName:(nonnull NSString *)anInterfaceName { Stop(__func__); }
- (nullable instancetype)initWithInterface:(nonnull AVBInterface *)anInterface { Stop(__func__); }
@end

@implementation AVBCentralManager
- (void)startControllerMatching { Stop(__func__); }
- (void)didAddInterface:(nonnull AVBInterface *)interface { Stop(__func__); }
- (void)didRemoveInterface:(nonnull AVBInterface *)interface { Stop(__func__); }
- (BOOL)streamingEnabledInterfacesOnly { Stop(__func__); }
+ (uint64_t)nextAvailableDynamicEntityID { Stop(__func__); }
+ (void)releaseDynamicEntityID:(uint64_t)entityID { Stop(__func__); }
+ (uint64_t)nextAvailableDynamicEntityModelID { Stop(__func__); }
+ (void)releaseDynamicEntityModelID:(uint64_t)entityModelID { Stop(__func__); }
@end

@implementation AVBEthernetInterface
@end

@implementation AVBIPAddress
- (nonnull instancetype)initWithIPv6Address:(nonnull const uint8_t *)ipv6Address { Stop(__func__); }
- (nonnull instancetype)initWithIPv6AddressData:(nonnull NSData *)ipv6Address { Stop(__func__); }
- (nonnull instancetype)initWithIPv4Address:(uint32_t)ipv4Address { Stop(__func__); }
- (nonnull instancetype)initWithSockAddr:(nonnull const struct sockaddr *)sockAddr { Stop(__func__); }
- (BOOL)representsIPv4Address { Stop(__func__); }
- (NSData *)ipv6Address { Stop(__func__); }
- (void)setIpv6Address:(NSData *)value { Stop(__func__); }
- (uint32_t)ipv4Address { Stop(__func__); }
- (void)setIpv4Address:(uint32_t)value { Stop(__func__); }
- (NSString *)stringRepresentation { Stop(__func__); }
- (void)setStringRepresentation:(NSString *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVBInterface
- (NSString *)interfaceName { Stop(__func__); }
- (AVB17221EntityDiscovery *)entityDiscovery { Stop(__func__); }
- (AVB17221AECPInterface *)aecp { Stop(__func__); }
- (AVB17221ACMPInterface *)acmp { Stop(__func__); }
+ (nullable AVBMACAddress *)macAddressForInterfaceNamed:(nonnull NSString *)anInterfaceName { Stop(__func__); }
+ (nullable NSArray<NSString *> *)supportedInterfaces { Stop(__func__); }
+ (BOOL)isAVBEnabledOnInterfaceNamed:(nonnull NSString *)anInterfaceName { Stop(__func__); }
+ (BOOL)isAVBCapableInterfaceNamed:(nonnull NSString *)anInterfaceName { Stop(__func__); }
- (nullable instancetype)initWithInterfaceName:(nonnull NSString *)anInterfaceName { Stop(__func__); }
+ (uint64_t)myEntityID { Stop(__func__); }
@end

@implementation AVBMACAddress
- (nonnull instancetype)initWithBytes:(nonnull const uint8_t *)bytes { Stop(__func__); }
- (const uint8_t *)bytes { Stop(__func__); }
- (NSData *)dataRepresentation { Stop(__func__); }
- (void)setDataRepresentation:(NSData *)value { Stop(__func__); }
- (NSString *)stringRepresentation { Stop(__func__); }
- (void)setStringRepresentation:(NSString *)value { Stop(__func__); }
- (BOOL)isMulticast { Stop(__func__); }
- (void)setMulticast:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end
