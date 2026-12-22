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
@property (assign, nullable) id delegate;
+ (instancetype)inquiryWithDelegate:(id)delegate;
- (instancetype)initWithDelegate:(id)delegate;
- (IOReturn)start;
- (IOReturn)stop;
@property (assign) uint8_t inquiryLength;
@property (assign) IOBluetoothDeviceSearchTypes searchType;
@property (assign) BOOL updateNewDeviceNames;
- (NSArray *)foundDevices;
- (void)clearFoundDevices;
- (void)setSearchCriteria:(BluetoothServiceClassMajor)inServiceClassMajor majorDeviceClass:(BluetoothDeviceClassMajor)inMajorDeviceClass minorDeviceClass:(BluetoothDeviceClassMinor)inMinorDeviceClass;
@end

API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothDeviceInquiryDelegate <NSObject>
@optional
- (void)deviceInquiryStarted:(IOBluetoothDeviceInquiry *)sender;
- (void)deviceInquiryDeviceFound:(IOBluetoothDeviceInquiry *)sender device:(IOBluetoothDevice *)device;
- (void)deviceInquiryUpdatingDeviceNamesStarted:(IOBluetoothDeviceInquiry *)sender devicesRemaining:(uint32_t)devicesRemaining;
- (void)deviceInquiryDeviceNameUpdated:(IOBluetoothDeviceInquiry *)sender device:(IOBluetoothDevice *)device devicesRemaining:(uint32_t)devicesRemaining;
- (void)deviceInquiryComplete:(IOBluetoothDeviceInquiry *)sender error:(IOReturn)error aborted:(BOOL)aborted;
@end

#ifdef __cplusplus
}
#endif
