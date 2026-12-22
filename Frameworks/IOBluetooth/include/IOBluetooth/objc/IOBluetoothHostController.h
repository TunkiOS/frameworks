#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/Bluetooth.h>

@class IOBluetoothDevice;

#ifdef __cplusplus
extern "C" {
#endif

/// This computer's Bluetooth.
API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothHostController : NSObject {
@private
    BluetoothHCIEventMask _eventCodeMask;
    BluetoothClassOfDevice _cachedClassOfDevice;
    NSTimer *_timerClassOfDeviceSetting;
    void *_eventListener;
    id _mReserved;
    id _mUnused000;
    id _mUnused001;
    id _mUnused002;
}
/// Is told of everything.
@property (weak) id delegate;
/// The one there is, or nil.
+ (instancetype)defaultController;
/// Whether it is on.
@property (readonly) BluetoothHCIPowerState powerState;
/// What kind of device this is.
- (BluetoothClassOfDevice)classOfDevice;
/// Says for some seconds that this is another kind of device.
- (IOReturn)setClassOfDevice:(BluetoothClassOfDevice)classOfDevice forTimeInterval:(NSTimeInterval)seconds;
/// Its address.
- (NSString *)addressAsString;
/// Its name.
- (NSString *)nameAsString;
@end

/// What a delegate can be told.
API_UNAVAILABLE(ios, tvos, watchos)
@interface NSObject(IOBluetoothHostControllerDelegate)
/// How strong the signal of a device is.
- (void)readRSSIForDeviceComplete:(id)controller device:(IOBluetoothDevice *)device info:(BluetoothHCIRSSIInfo *)info error:(IOReturn)error;
/// How good the connection to a device is.
- (void)readLinkQualityForDeviceComplete:(id)controller device:(IOBluetoothDevice *)device info:(BluetoothHCILinkQualityInfo *)info error:(IOReturn)error;
@end

/// Sent when Bluetooth was turned on.
extern NSString *const IOBluetoothHostControllerPoweredOnNotification;
/// Sent when Bluetooth was turned off.
extern NSString *const IOBluetoothHostControllerPoweredOffNotification;

#ifdef __cplusplus
}
#endif
