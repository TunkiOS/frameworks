#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/Bluetooth.h>
#import <IOBluetooth/IOBluetoothUserLib.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The identifier of a service or protocol.
API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothSDPUUID : NSData {
@protected
    NSData *mUUIDData;
    void *_mReserved;
}
/// Makes one of 2, 4 or 16 bytes.
+ (instancetype)uuidWithBytes:(const void *)bytes length:(unsigned int)length;
/// Makes one of 2, 4 or 16 bytes.
+ (instancetype)uuidWithData:(NSData *)data;
/// Makes one of 2 bytes.
+ (instancetype)uuid16:(BluetoothSDPUUID16)uuid16;
/// Makes one of 4 bytes.
+ (instancetype)uuid32:(BluetoothSDPUUID32)uuid32;
/// The identifier of a reference for C.
+ (instancetype)withSDPUUIDRef:(IOBluetoothSDPUUIDRef)sdpUUIDRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Makes one of 2 bytes.
- (instancetype)initWithUUID16:(BluetoothSDPUUID16)uuid16;
/// Makes one of 4 bytes.
- (instancetype)initWithUUID32:(BluetoothSDPUUID32)uuid32;
/// A reference for C.
- (IOBluetoothSDPUUIDRef)getSDPUUIDRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// The same in another number of bytes, or nil if it doesn't fit.
- (instancetype)getUUIDWithLength:(unsigned int)newLength;
/// Whether both are the same, whatever their lengths.
- (BOOL)isEqualToUUID:(IOBluetoothSDPUUID *)otherUUID;
/// The class that is written to archives.
- (Class)classForCoder;
/// The class that is written to archives.
- (Class)classForArchiver;
/// The class that is sent to other programs.
- (Class)classForPortCoder;
@end

#ifdef __cplusplus
}
#endif
