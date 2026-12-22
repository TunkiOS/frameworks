#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVBMACAddress;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB17221AECPMessage : NSObject <NSCopying>
@property (assign) AVB17221AECPMessageType messageType;
@property (assign) AVB17221AECPStatusCode status;
@property (assign) uint64_t targetEntityID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint64_t controllerEntityID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (assign) uint16_t sequenceID;
@property (copy) AVBMACAddress * _Nonnull sourceMAC;
+ (nullable NSError *)errorForStatusCode:(AVB17221AECPStatusCode)statusCode;
- (nullable NSError *)errorForStatusCode;
@end

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB17221AECPAEMMessage : AVB17221AECPMessage {
@private
    uint16_t rawCommandType;
}
@property (assign) AVB17221AEMCommandType commandType;
@property (getter=isUnsolicited, assign) BOOL unsolicited;
@property (getter=isControllerRequest, assign) BOOL controllerRequest API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@property (copy, nullable) NSData *commandSpecificData;
+ (nonnull AVB17221AECPAEMMessage *)commandMessage;
+ (nonnull AVB17221AECPAEMMessage *)responseMessage;
+ (nonnull AVB17221AECPAEMMessage *)responseMessageFromCommandMessage:(nonnull AVB17221AECPAEMMessage *)commandMessage;
@end

@class AVB17221AECPAddressAccessTLV;

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB17221AECPAddressAccessMessage : AVB17221AECPMessage
@property (copy, nullable) NSArray<AVB17221AECPAddressAccessTLV *> *tlvs;
+ (nonnull AVB17221AECPAddressAccessMessage *)commandMessage;
+ (nonnull AVB17221AECPAddressAccessMessage *)responseMessage;
@end

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB17221AECPAddressAccessTLV : NSObject
@property (assign) AVB17221AECPAddressAccessTLVMode mode;
@property (assign) uint64_t address;
@property (copy, nullable) NSData *memoryData;
@end

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB17221AECPAVCMessage : AVB17221AECPMessage
@property (copy, nullable) NSData *commandResponse;
@end

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB17221AECPVendorMessage : AVB17221AECPMessage
@property (assign) uint64_t protocolID;
@property (copy, nullable) NSData *protocolSpecificData;
@end

#ifdef __cplusplus
}
#endif
