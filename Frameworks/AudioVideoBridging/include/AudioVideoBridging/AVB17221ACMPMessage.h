#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVBMACAddress;
@class AVBIPAddress;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB17221ACMPMessage : NSObject <NSCopying>
@property (assign) AVB17221ACMPMessageType messageType;
@property (assign) AVB17221ACMPStatusCode status;
@property (assign) uint64_t streamID;
@property (assign) uint64_t controllerEntityID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint64_t talkerEntityID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint64_t listenerEntityID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint16_t talkerUniqueID;
@property (assign) uint16_t listenerUniqueID;
@property (copy, nullable) AVBMACAddress *destinationMAC;
@property (assign) uint16_t connectionCount;
@property (assign) uint16_t sequenceID;
@property (assign) AVB17221ACMPFlags flags;
@property (assign) uint16_t vlanID;
@property (assign) uint16_t connectedListenersEntries API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos);
@property (assign) bool connectedListenersEntriesValid API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos);
@property (assign) AVB17221ACMPIPFlag ipFlags API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint16_t sourcePort API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint16_t destinationPort API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos);
@property (copy) AVBIPAddress *sourceIPAddress API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos);
@property (copy) AVBIPAddress *destinationIPAddress API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos);
@property (copy, nullable) AVBMACAddress *sourceMAC;
+ (nullable NSError *)errorForStatusCode:(AVB17221ACMPStatusCode)statusCode;
- (nullable NSError *)errorForStatusCode;
@end

#ifdef __cplusplus
}
#endif
