#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/Bluetooth.h>

@class IOBluetoothSDPDataElement;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothSDPServiceAttribute : NSObject <NSCoding, NSSecureCoding> {
@protected
    BluetoothSDPServiceAttributeID mAttributeID;
    IOBluetoothSDPDataElement *mAttributeDataElement;
    IOBluetoothSDPDataElement *mAttributeIDDataElement;
    void *_mReserved;
}
+ (instancetype)withID:(BluetoothSDPServiceAttributeID)newAttributeID attributeElementValue:(NSObject *)attributeElementValue;
+ (instancetype)withID:(BluetoothSDPServiceAttributeID)newAttributeID attributeElement:(IOBluetoothSDPDataElement *)attributeElement;
- (instancetype)initWithID:(BluetoothSDPServiceAttributeID)newAttributeID attributeElementValue:(NSObject *)attributeElementValue;
- (instancetype)initWithID:(BluetoothSDPServiceAttributeID)newAttributeID attributeElement:(IOBluetoothSDPDataElement *)attributeElement;
- (BluetoothSDPServiceAttributeID)getAttributeID;
- (IOBluetoothSDPDataElement *)getDataElement;
- (IOBluetoothSDPDataElement *)getIDDataElement;
@end

#ifdef __cplusplus
}
#endif
