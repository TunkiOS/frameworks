#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/Bluetooth.h>
#import <IOBluetooth/IOBluetoothUserLib.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothSDPUUID : NSData {
@protected
    NSData *mUUIDData;
    void *_mReserved;
}
+ (instancetype)uuidWithBytes:(const void *)bytes length:(unsigned int)length;
+ (instancetype)uuidWithData:(NSData *)data;
+ (instancetype)uuid16:(BluetoothSDPUUID16)uuid16;
+ (instancetype)uuid32:(BluetoothSDPUUID32)uuid32;
+ (instancetype)withSDPUUIDRef:(IOBluetoothSDPUUIDRef)sdpUUIDRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
- (instancetype)initWithUUID16:(BluetoothSDPUUID16)uuid16;
- (instancetype)initWithUUID32:(BluetoothSDPUUID32)uuid32;
- (IOBluetoothSDPUUIDRef)getSDPUUIDRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
- (instancetype)getUUIDWithLength:(unsigned int)newLength;
- (BOOL)isEqualToUUID:(IOBluetoothSDPUUID *)otherUUID;
- (Class)classForCoder;
- (Class)classForArchiver;
- (Class)classForPortCoder;
@end

#ifdef __cplusplus
}
#endif
