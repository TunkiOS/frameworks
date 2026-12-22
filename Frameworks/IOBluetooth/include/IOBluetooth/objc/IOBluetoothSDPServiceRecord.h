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

/// What a service says of itself.
API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothSDPServiceRecord : NSObject <NSCoding, NSSecureCoding> {
@protected
    NSDictionary *mAttributeDictionary;
    IOBluetoothDevice *mDeviceForService;
    NSArray *sortedAttributes;
}
/// Offers a service to other devices.
+ (instancetype)publishedServiceRecordWithDictionary:(NSDictionary *)serviceDict;
/// No longer offers it.
- (IOReturn)removeServiceRecord;
/// Makes one of a dictionary.
+ (instancetype)withServiceDictionary:(NSDictionary *)serviceDict device:(IOBluetoothDevice *)device;
/// Makes one of a dictionary.
- (instancetype)initWithServiceDictionary:(NSDictionary *)serviceDict device:(IOBluetoothDevice *)device;
/// The service of a reference for C.
+ (instancetype)withSDPServiceRecordRef:(IOBluetoothSDPServiceRecordRef)sdpServiceRecordRef;
/// A reference for C.
- (IOBluetoothSDPServiceRecordRef)getSDPServiceRecordRef;
/// The device.
@property (readonly, retain) IOBluetoothDevice *device;
/// The device.
- (IOBluetoothDevice *)getDevice API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Everything it says, by number.
@property (readonly, copy) NSDictionary *attributes;
/// Everything it says, the older way.
- (NSDictionary *)getAttributes API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// What it says under a number, or nil.
- (IOBluetoothSDPDataElement *)getAttributeDataElement:(BluetoothSDPServiceAttributeID)attributeID;
/// Its name.
- (NSString *)getServiceName;
/// The number of its serial channel.
- (IOReturn)getRFCOMMChannelID:(BluetoothRFCOMMChannelID *)rfcommChannelID;
/// The number of its protocol.
- (IOReturn)getL2CAPPSM:(BluetoothL2CAPPSM *)outPSM;
/// Its number.
- (IOReturn)getServiceRecordHandle:(BluetoothSDPServiceRecordHandle *)outServiceRecordHandle;
/// Whether a short identifier is in it.
- (BOOL)matchesUUID16:(BluetoothSDPUUID16)uuid16;
/// Whether all of some identifiers are in it.
- (BOOL)matchesUUIDArray:(NSArray *)uuidArray;
/// Whether all identifiers of one of some lists are in it.
- (BOOL)matchesSearchArray:(NSArray *)searchArray;
/// Whether one of some identifiers is in it.
- (BOOL)hasServiceFromArray:(NSArray *)array;
/// Everything it says, in order.
@property (readonly, copy) NSArray *sortedAttributes;
@end

#ifdef __cplusplus
}
#endif
