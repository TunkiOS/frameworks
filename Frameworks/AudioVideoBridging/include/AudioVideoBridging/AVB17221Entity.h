#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOKit/IOKitLib.h>
#import <IOKit/network/IOEthernetController.h>

@class AVB17221EntityDiscovery;
@class AVBMACAddress;
@protocol AVB17221EntityPublisher;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB17221Entity : NSObject
@property (getter=isLocalEntity, assign) BOOL localEntity;
@property (assign) uint8_t timeToLive;
@property (assign) uint64_t entityID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint64_t entityModelID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (assign) AVB17221ADPEntityCapabilities entityCapabilities;
@property (assign) uint16_t talkerStreamSources;
@property (assign) AVB17221ADPTalkerCapabilities talkerCapabilities;
@property (assign) uint16_t listenerStreamSinks;
@property (assign) AVB17221ADPListenerCapabilities listenerCapabilities;
@property (assign) AVB17221ADPControllerCapabilities controllerCapabilities;
@property (assign) uint32_t availableIndex;
@property (assign) uint64_t gPTPGrandmasterID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint8_t gPTPDomainNumber API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint16_t identifyControlIndex API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint16_t interfaceIndex API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint64_t associationID;
@property (assign) uint16_t currentConfigurationIndex API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos);
@property (copy) NSArray<AVBMACAddress *> * _Nonnull macAddresses;
@property (weak, nullable) AVB17221EntityDiscovery *entityDiscovery;
@end

#ifdef __cplusplus
}
#endif
