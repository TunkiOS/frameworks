#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/Bluetooth.h>
#import <IOBluetooth/IOBluetoothUserLib.h>

@class IOBluetoothDevice;
@class IOBluetoothSDPDataElement;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothSDPServiceRecord : NSObject <NSCoding, NSSecureCoding> {
@protected
    NSDictionary *mAttributeDictionary;
    IOBluetoothDevice *mDeviceForService;
    NSArray *sortedAttributes;
}
+ (instancetype)publishedServiceRecordWithDictionary:(NSDictionary *)serviceDict;
- (IOReturn)removeServiceRecord;
+ (instancetype)withServiceDictionary:(NSDictionary *)serviceDict device:(IOBluetoothDevice *)device;
- (instancetype)initWithServiceDictionary:(NSDictionary *)serviceDict device:(IOBluetoothDevice *)device;
+ (instancetype)withSDPServiceRecordRef:(IOBluetoothSDPServiceRecordRef)sdpServiceRecordRef;
- (IOBluetoothSDPServiceRecordRef)getSDPServiceRecordRef;
@property (readonly, retain) IOBluetoothDevice *device;
- (IOBluetoothDevice *)getDevice API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
@property (readonly, copy) NSDictionary *attributes;
- (NSDictionary *)getAttributes API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
- (IOBluetoothSDPDataElement *)getAttributeDataElement:(BluetoothSDPServiceAttributeID)attributeID;
- (NSString *)getServiceName;
- (IOReturn)getRFCOMMChannelID:(BluetoothRFCOMMChannelID *)rfcommChannelID;
- (IOReturn)getL2CAPPSM:(BluetoothL2CAPPSM *)outPSM;
- (IOReturn)getServiceRecordHandle:(BluetoothSDPServiceRecordHandle *)outServiceRecordHandle;
- (BOOL)matchesUUID16:(BluetoothSDPUUID16)uuid16;
- (BOOL)matchesUUIDArray:(NSArray *)uuidArray;
- (BOOL)matchesSearchArray:(NSArray *)searchArray;
- (BOOL)hasServiceFromArray:(NSArray *)array;
@property (readonly, copy) NSArray *sortedAttributes;
@end

#ifdef __cplusplus
}
#endif
