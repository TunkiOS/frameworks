#pragma once
#include <os/availability.h>
#import <IOBluetooth/Bluetooth.h>
#import <IOBluetooth/IOBluetoothUserLib.h>

@class NSMutableArray<ObjectType>;
@class IOBluetoothDevice;
@protocol IOBluetoothDeviceInquiryDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// Looks for devices.
API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothDeviceInquiry : NSObject {
@private
    void *_nameRequestHintType;
    IOBluetoothDeviceSearchAttributes *_searchAttributes;
    void *_deviceAttributes;
    id _mReserved;
    id _mUnused000;
    id _mUnused001;
    id _mUnused002;
    BluetoothServiceClassMajor _serviceClassMajor;
    BluetoothDeviceClassMajor _deviceClassMajor;
    BluetoothDeviceClassMinor _deviceClassMinor;
    uint8_t _inquiryLength;
    BluetoothHCIResponseCount _inquiryMaxItems;
    NSMutableArray *_deviceResults;
    NSMutableArray *_devicesPendingNames;
    uint8_t _currentActivity;
    BOOL _remoteNameRequestInProgress;
    BOOL _infSearch;
    BOOL _sendDuplicates;
    BOOL _aborted;
    BOOL _updateNewDeviceNames;
}
/// Is told of everything.
@property (assign, nullable) id delegate;
/// Makes one.
+ (instancetype)inquiryWithDelegate:(id)delegate;
/// Makes one.
- (instancetype)initWithDelegate:(id)delegate;
/// Starts.
- (IOReturn)start;
/// Stops.
- (IOReturn)stop;
/// How many seconds to look.
@property (assign) uint8_t inquiryLength;
/// Which devices to look for.
@property (assign) IOBluetoothDeviceSearchTypes searchType;
/// Whether to read the names of what was found.
@property (assign) BOOL updateNewDeviceNames;
/// What was found.
- (NSArray *)foundDevices;
/// Forgets what was found.
- (void)clearFoundDevices;
/// Looks only for some kinds of devices.
- (void)setSearchCriteria:(BluetoothServiceClassMajor)inServiceClassMajor majorDeviceClass:(BluetoothDeviceClassMajor)inMajorDeviceClass minorDeviceClass:(BluetoothDeviceClassMinor)inMinorDeviceClass;
@end

/// Is told what is found.
API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothDeviceInquiryDelegate <NSObject>
@optional
/// It has started.
- (void)deviceInquiryStarted:(IOBluetoothDeviceInquiry *)sender;
/// A device was found.
- (void)deviceInquiryDeviceFound:(IOBluetoothDeviceInquiry *)sender device:(IOBluetoothDevice *)device;
/// It starts to read names.
- (void)deviceInquiryUpdatingDeviceNamesStarted:(IOBluetoothDeviceInquiry *)sender devicesRemaining:(uint32_t)devicesRemaining;
/// The name of a device was read.
- (void)deviceInquiryDeviceNameUpdated:(IOBluetoothDeviceInquiry *)sender device:(IOBluetoothDevice *)device devicesRemaining:(uint32_t)devicesRemaining;
/// It has ended.
- (void)deviceInquiryComplete:(IOBluetoothDeviceInquiry *)sender error:(IOReturn)error aborted:(BOOL)aborted;
@end

#ifdef __cplusplus
}
#endif
