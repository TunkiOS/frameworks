#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/Bluetooth.h>
#import <IOBluetooth/IOBluetoothUserLib.h>

@class IOBluetoothSDPUUID;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothSDPDataElement : NSObject <NSCoding, NSSecureCoding> {
@protected
    BluetoothSDPDataElementTypeDescriptor mTypeDescriptor;
    BluetoothSDPDataElementSizeDescriptor mSizeDescriptor;
    uint32_t mSize;
    NSObject *mValue;
    void *_mReserved;
}
+ (instancetype)withElementValue:(NSObject *)element;
+ (instancetype)withType:(BluetoothSDPDataElementTypeDescriptor)type sizeDescriptor:(BluetoothSDPDataElementSizeDescriptor)newSizeDescriptor size:(uint32_t)newSize value:(NSObject *)newValue;
+ (instancetype)withSDPDataElementRef:(IOBluetoothSDPDataElementRef)sdpDataElementRef;
- (instancetype)initWithElementValue:(NSObject *)element;
- (instancetype)initWithType:(BluetoothSDPDataElementTypeDescriptor)newType sizeDescriptor:(BluetoothSDPDataElementSizeDescriptor)newSizeDescriptor size:(uint32_t)newSize value:(NSObject *)newValue;
- (IOBluetoothSDPDataElementRef)getSDPDataElementRef;
- (BluetoothSDPDataElementTypeDescriptor)getTypeDescriptor;
- (BluetoothSDPDataElementSizeDescriptor)getSizeDescriptor;
- (uint32_t)getSize;
- (NSNumber *)getNumberValue;
- (NSData *)getDataValue;
- (NSString *)getStringValue;
- (NSArray *)getArrayValue;
- (IOBluetoothSDPUUID *)getUUIDValue;
- (NSObject *)getValue;
- (BOOL)containsDataElement:(IOBluetoothSDPDataElement *)dataElement;
- (BOOL)containsValue:(NSObject *)cmpValue;
@end

#ifdef __cplusplus
}
#endif
