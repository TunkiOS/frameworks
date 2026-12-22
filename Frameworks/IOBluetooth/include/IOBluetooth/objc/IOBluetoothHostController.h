#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/Bluetooth.h>

@class IOBluetoothDevice;

#ifdef __cplusplus
extern "C" {
#endif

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
@property (weak) id delegate;
+ (instancetype)defaultController;
@property (readonly) BluetoothHCIPowerState powerState;
- (BluetoothClassOfDevice)classOfDevice;
- (IOReturn)setClassOfDevice:(BluetoothClassOfDevice)classOfDevice forTimeInterval:(NSTimeInterval)seconds;
- (NSString *)addressAsString;
- (NSString *)nameAsString;
@end

API_UNAVAILABLE(ios, tvos, watchos)
@interface NSObject(IOBluetoothHostControllerDelegate)
- (void)readRSSIForDeviceComplete:(id)controller device:(IOBluetoothDevice *)device info:(BluetoothHCIRSSIInfo *)info error:(IOReturn)error;
- (void)readLinkQualityForDeviceComplete:(id)controller device:(IOBluetoothDevice *)device info:(BluetoothHCILinkQualityInfo *)info error:(IOReturn)error;
@end

extern NSString *const IOBluetoothHostControllerPoweredOnNotification;
extern NSString *const IOBluetoothHostControllerPoweredOffNotification;

#ifdef __cplusplus
}
#endif
