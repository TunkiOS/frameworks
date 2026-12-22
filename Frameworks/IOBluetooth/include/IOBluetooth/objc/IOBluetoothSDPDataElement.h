#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/Bluetooth.h>
#import <IOBluetooth/IOBluetoothUserLib.h>

@class IOBluetoothSDPUUID;

#ifdef __cplusplus
extern "C" {
#endif

/// A value in a service record.
API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothSDPDataElement : NSObject <NSCoding, NSSecureCoding> {
@protected
    BluetoothSDPDataElementTypeDescriptor mTypeDescriptor;
    BluetoothSDPDataElementSizeDescriptor mSizeDescriptor;
    uint32_t mSize;
    NSObject *mValue;
    void *_mReserved;
}
/// Makes one of a string, number, data, identifier, array or dictionary.
+ (instancetype)withElementValue:(NSObject *)element;
/// Makes one of a type.
+ (instancetype)withType:(BluetoothSDPDataElementTypeDescriptor)type sizeDescriptor:(BluetoothSDPDataElementSizeDescriptor)newSizeDescriptor size:(uint32_t)newSize value:(NSObject *)newValue;
/// The value of a reference for C.
+ (instancetype)withSDPDataElementRef:(IOBluetoothSDPDataElementRef)sdpDataElementRef;
/// Makes one of a string, number, data, identifier, array or dictionary.
- (instancetype)initWithElementValue:(NSObject *)element;
/// Makes one of a type.
- (instancetype)initWithType:(BluetoothSDPDataElementTypeDescriptor)newType sizeDescriptor:(BluetoothSDPDataElementSizeDescriptor)newSizeDescriptor size:(uint32_t)newSize value:(NSObject *)newValue;
/// A reference for C.
- (IOBluetoothSDPDataElementRef)getSDPDataElementRef;
/// Its type.
- (BluetoothSDPDataElementTypeDescriptor)getTypeDescriptor;
/// How its size is written.
- (BluetoothSDPDataElementSizeDescriptor)getSizeDescriptor;
/// How many bytes it has.
- (uint32_t)getSize;
/// The number, or nil.
- (NSNumber *)getNumberValue;
/// The data, or nil.
- (NSData *)getDataValue;
/// The text, or nil.
- (NSString *)getStringValue;
/// The values in it, or nil.
- (NSArray *)getArrayValue;
/// The identifier, or nil.
- (IOBluetoothSDPUUID *)getUUIDValue;
/// The value, whatever it is.
- (NSObject *)getValue;
/// Whether another is in it.
- (BOOL)containsDataElement:(IOBluetoothSDPDataElement *)dataElement;
/// Whether a value is in it.
- (BOOL)containsValue:(NSObject *)cmpValue;
@end

#ifdef __cplusplus
}
#endif
