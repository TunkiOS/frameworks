#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/Bluetooth.h>

@class IOBluetoothSDPDataElement;

#ifdef __cplusplus
extern "C" {
#endif

/// Something that a service says of itself.
API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothSDPServiceAttribute : NSObject <NSCoding, NSSecureCoding> {
@protected
    BluetoothSDPServiceAttributeID mAttributeID;
    IOBluetoothSDPDataElement *mAttributeDataElement;
    IOBluetoothSDPDataElement *mAttributeIDDataElement;
    void *_mReserved;
}
/// Makes one of a number and a value.
+ (instancetype)withID:(BluetoothSDPServiceAttributeID)newAttributeID attributeElementValue:(NSObject *)attributeElementValue;
/// Makes one of a number and an element.
+ (instancetype)withID:(BluetoothSDPServiceAttributeID)newAttributeID attributeElement:(IOBluetoothSDPDataElement *)attributeElement;
/// Makes one of a number and a value.
- (instancetype)initWithID:(BluetoothSDPServiceAttributeID)newAttributeID attributeElementValue:(NSObject *)attributeElementValue;
/// Makes one of a number and an element.
- (instancetype)initWithID:(BluetoothSDPServiceAttributeID)newAttributeID attributeElement:(IOBluetoothSDPDataElement *)attributeElement;
/// Its number.
- (BluetoothSDPServiceAttributeID)getAttributeID;
/// Its value.
- (IOBluetoothSDPDataElement *)getDataElement;
/// Its number as an element.
- (IOBluetoothSDPDataElement *)getIDDataElement;
@end

#ifdef __cplusplus
}
#endif
